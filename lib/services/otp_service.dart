import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class _PendingOtpRecord {
  final String code;
  final DateTime expiresAt;

  const _PendingOtpRecord({
    required this.code,
    required this.expiresAt,
  });
}

/// Hasil pengiriman email OTP melalui EmailJS REST API.
class OtpSendResult {
  final bool success;
  final DateTime? expiresAt;
  final String? errorMessage;

  const OtpSendResult({
    required this.success,
    this.expiresAt,
    this.errorMessage,
  });
}

/// Hasil verifikasi input 6-digit OTP pengguna.
class OtpVerifyResult {
  final bool isValid;
  final String? errorMessage;

  const OtpVerifyResult({
    required this.isValid,
    this.errorMessage,
  });
}

/// Service pengiriman & verifikasi 6-digit Email OTP via EmailJS REST API.
///
/// Seluruh kredensial dibaca dari `--dart-define` agar tidak pernah hardcoded
/// di dalam kode sumber / repository GitHub:
/// - `EMAILJS_SERVICE_ID`
/// - `EMAILJS_TEMPLATE_ID`
/// - `EMAILJS_PUBLIC_KEY`
class OtpService {
  OtpService._();

  static final OtpService instance = OtpService._();

  static const String emailJsServiceId = String.fromEnvironment(
    'EMAILJS_SERVICE_ID',
    defaultValue: '',
  );
  static const String emailJsTemplateId = String.fromEnvironment(
    'EMAILJS_TEMPLATE_ID',
    defaultValue: '',
  );
  static const String emailJsPublicKey = String.fromEnvironment(
    'EMAILJS_PUBLIC_KEY',
    defaultValue: '',
  );

  static const String emailJsEndpoint =
      'https://api.emailjs.com/api/v1.0/email/send';
  static const Duration otpValidity = Duration(minutes: 5);
  static const Duration _httpTimeout = Duration(seconds: 12);

  final Map<String, _PendingOtpRecord> _pendingByEmail = {};

  /// Mengembalikan `true` jika ketiga kredensial EmailJS telah diberikan lewat `--dart-define`.
  static bool get isConfigured =>
      emailJsServiceId.trim().isNotEmpty &&
      emailJsTemplateId.trim().isNotEmpty &&
      emailJsPublicKey.trim().isNotEmpty;

  /// Mengembalikan daftar nama variabel env yang belum dikonfigurasi.
  static List<String> get missingConfigKeys {
    final missing = <String>[];
    if (emailJsServiceId.trim().isEmpty) missing.add('EMAILJS_SERVICE_ID');
    if (emailJsTemplateId.trim().isEmpty) missing.add('EMAILJS_TEMPLATE_ID');
    if (emailJsPublicKey.trim().isEmpty) missing.add('EMAILJS_PUBLIC_KEY');
    return missing;
  }

  /// Generate kode OTP 6 digit acak aman secara kriptografis (`100000`–`999999`).
  String generateOtpCode() {
    final secureRandom = Random.secure();
    final value = 100000 + secureRandom.nextInt(900000);
    return value.toString();
  }

  /// Membuat kode OTP 6 digit baru (berlaku 5 menit) dan mengirimkannya
  /// ke [email] menggunakan EmailJS REST API.
  Future<OtpSendResult> sendOtp({
    required String email,
    required String userName,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) {
      return const OtpSendResult(
        success: false,
        errorMessage: 'Alamat email tidak boleh kosong.',
      );
    }

    if (!isConfigured) {
      final missing = missingConfigKeys.join(', ');
      return OtpSendResult(
        success: false,
        errorMessage:
            'Konfigurasi EmailJS belum lengkap ($missing). Jalankan aplikasi dengan --dart-define sesuai panduan .env.example.',
      );
    }

    final code = generateOtpCode();
    final resolvedName =
        userName.trim().isNotEmpty ? userName.trim() : 'Paddock Member';

    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (!kIsWeb) 'origin': 'http://localhost',
    };

    final payload = <String, dynamic>{
      'service_id': emailJsServiceId.trim(),
      'template_id': emailJsTemplateId.trim(),
      'user_id': emailJsPublicKey.trim(),
      'template_params': {
        'to_email': normalizedEmail,
        'user_name': resolvedName,
        'otp_code': code,
      },
    };

    try {
      final response = await http
          .post(
            Uri.parse(emailJsEndpoint),
            headers: headers,
            body: jsonEncode(payload),
          )
          .timeout(_httpTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final expiresAt = DateTime.now().add(otpValidity);
        _pendingByEmail[normalizedEmail] = _PendingOtpRecord(
          code: code,
          expiresAt: expiresAt,
        );
        return OtpSendResult(
          success: true,
          expiresAt: expiresAt,
        );
      }

      final detail = response.body.trim();
      if (kDebugMode) {
        debugPrint(
          '[OtpService.sendOtp] HTTP ${response.statusCode}: $detail',
        );
      }
      return OtpSendResult(
        success: false,
        errorMessage: detail.isNotEmpty
            ? 'Gagal mengirim kode OTP (HTTP ${response.statusCode}): $detail'
            : 'Gagal mengirim kode OTP (HTTP ${response.statusCode}). Periksa konfigurasi EmailJS Anda.',
      );
    } on TimeoutException {
      return const OtpSendResult(
        success: false,
        errorMessage:
            'Koneksi timeout saat mengirim kode OTP. Periksa internet Anda lalu coba lagi.',
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[OtpService.sendOtp] Error: $e');
      }
      return OtpSendResult(
        success: false,
        errorMessage: 'Tidak dapat mengirim email OTP saat ini: $e',
      );
    }
  }

  /// Memverifikasi kecocokan dan masa berlaku (5 menit) kode OTP 6 digit.
  OtpVerifyResult verifyOtp({
    required String email,
    required String inputCode,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final cleaned = inputCode.replaceAll(RegExp(r'\D'), '');

    if (cleaned.length != 6) {
      return const OtpVerifyResult(
        isValid: false,
        errorMessage: 'Masukkan 6 digit kode OTP secara lengkap.',
      );
    }

    final pending = _pendingByEmail[normalizedEmail];
    if (pending == null) {
      return const OtpVerifyResult(
        isValid: false,
        errorMessage:
            'Kode OTP tidak ditemukan. Tekan "Kirim Ulang Kode" untuk meminta kode baru.',
      );
    }

    if (DateTime.now().isAfter(pending.expiresAt)) {
      _pendingByEmail.remove(normalizedEmail);
      return const OtpVerifyResult(
        isValid: false,
        errorMessage:
            'Kode OTP sudah kedaluwarsa (melebihi 5 menit). Silakan kirim ulang kode baru.',
      );
    }

    if (pending.code != cleaned) {
      return const OtpVerifyResult(
        isValid: false,
        errorMessage:
            'Kode OTP tidak sesuai. Periksa kembali inbox atau folder Spam email Anda.',
      );
    }

    return const OtpVerifyResult(isValid: true);
  }

  /// Menghapus sesi OTP setelah pembuatan akun berhasil.
  void clearOtp(String email) {
    _pendingByEmail.remove(email.trim().toLowerCase());
  }
}
