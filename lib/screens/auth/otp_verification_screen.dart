import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_strings.dart';
import '../../services/auth_service.dart';
import '../../services/otp_service.dart';
import '../../services/user_preferences_service.dart';
import '../main_shell.dart';

/// Halaman verifikasi 6-Digit Email OTP sebelum akun Firebase resmi dibuat.
/// Adaptif penuh untuk Light Mode & Dark Mode serta mendukung auto-advance,
/// backspace antar kotak, dan paste 6 digit sekaligus.
class OtpVerificationScreen extends StatefulWidget {
  final String name;
  final String username;
  final String email;
  final String password;

  const OtpVerificationScreen({
    super.key,
    required this.name,
    required this.username,
    required this.email,
    required this.password,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  static const int _otpLength = 6;
  static const int _resendCooldownSeconds = 60;

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  late final List<FocusNode> _keyListenerNodes;

  Timer? _cooldownTimer;
  int _secondsRemaining = _resendCooldownSeconds;
  bool _isVerifying = false;
  bool _isResending = false;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_otpLength, (_) => TextEditingController());
    _focusNodes = List.generate(_otpLength, (_) => FocusNode());
    _keyListenerNodes = List.generate(
      _otpLength,
      (_) => FocusNode(skipTraversal: true, canRequestFocus: false),
    );
    _startCooldown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNodes.first.requestFocus();
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    for (final k in _keyListenerNodes) {
      k.dispose();
    }
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _secondsRemaining = _resendCooldownSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining -= 1);
      }
    });
  }

  String get _currentOtp =>
      _controllers.map((c) => c.text.trim()).join();

  void _clearOtpBoxes() {
    for (final c in _controllers) {
      c.clear();
    }
    if (mounted) {
      _focusNodes.first.requestFocus();
    }
  }

  void _handleBoxChanged(int index, String rawValue) {
    final digitsOnly = rawValue.replaceAll(RegExp(r'\D'), '');

    if (_inlineError != null) {
      setState(() => _inlineError = null);
    }

    // Dukung paste multi-digit / 6 digit sekaligus pada kotak mana pun
    if (digitsOnly.length > 1) {
      final start = digitsOnly.length >= _otpLength ? 0 : index;
      var cursor = start;
      for (var i = 0; i < digitsOnly.length && cursor < _otpLength; i++) {
        _controllers[cursor].text = digitsOnly[i];
        _controllers[cursor].selection = const TextSelection.collapsed(
          offset: 1,
        );
        cursor++;
      }
      if (cursor >= _otpLength) {
        _focusNodes.last.unfocus();
      } else {
        _focusNodes[cursor].requestFocus();
      }
      setState(() {});
      return;
    }

    if (digitsOnly.isEmpty) {
      if (_controllers[index].text.isNotEmpty) {
        _controllers[index].clear();
      }
      setState(() {});
      return;
    }

    final singleChar = digitsOnly[0];
    if (_controllers[index].text != singleChar) {
      _controllers[index].text = singleChar;
      _controllers[index].selection = const TextSelection.collapsed(offset: 1);
    }

    if (index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    } else {
      _focusNodes[index].unfocus();
    }
    setState(() {});
  }

  void _handleBoxKeyEvent(int index, KeyEvent event) {
    if (event is! KeyDownEvent) return;
    if (event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      setState(() {});
    }
  }

  Future<void> _handleResend(bool isId) async {
    if (_isResending || _isVerifying || _secondsRemaining > 0) return;

    setState(() {
      _isResending = true;
      _inlineError = null;
    });

    final result = await OtpService.instance.sendOtp(
      email: widget.email,
      userName: widget.name,
    );

    if (!mounted) return;
    setState(() => _isResending = false);

    if (!result.success) {
      setState(() {
        _inlineError = result.errorMessage ??
            (isId
                ? 'Gagal mengirim ulang kode OTP.'
                : 'Failed to resend OTP code.');
      });
      return;
    }

    _clearOtpBoxes();
    _startCooldown();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isId
              ? 'Kode OTP baru telah dikirim ke ${widget.email}.'
              : 'A new OTP code has been sent to ${widget.email}.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleVerifyAndRegister(bool isId) async {
    FocusScope.of(context).unfocus();
    final code = _currentOtp;

    if (code.length < _otpLength) {
      setState(() {
        _inlineError = isId
            ? 'Masukkan 6 digit kode OTP secara lengkap.'
            : 'Please enter all 6 digits of the OTP code.';
      });
      return;
    }

    final verify = OtpService.instance.verifyOtp(
      email: widget.email,
      inputCode: code,
    );
    if (!verify.isValid) {
      setState(() {
        _inlineError = verify.errorMessage ??
            (isId
                ? 'Kode OTP salah atau sudah kedaluwarsa.'
                : 'Invalid or expired OTP code.');
      });
      return;
    }

    setState(() {
      _isVerifying = true;
      _inlineError = null;
    });

    try {
      final cred = await AuthService.instance.register(
        name: widget.name,
        email: widget.email,
        password: widget.password,
        username: widget.username,
      );

      final uid = cred.user?.uid;
      if (uid != null) {
        try {
          await UserPreferencesService.instance.update(
            uid: uid,
            displayName: widget.name,
            username: widget.username,
            defaultSeries: UserPreferencesService.instance.current.defaultSeries,
          );
        } on ProfileSyncException catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(e.message),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      }

      OtpService.instance.clearOtp(widget.email);

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (mounted) setState(() => _inlineError = e.toString());
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          _inlineError = '${e.message ?? 'Pendaftaran gagal.'} [${e.code}]';
        });
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        setState(() {
          _inlineError = '${e.message ?? 'Kesalahan Firebase.'} [${e.code}]';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _inlineError = 'Gagal membuat akun: $e');
      }
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  String _formatCountdown(int seconds) {
    final mm = (seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (seconds % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    final strings =
        AppStrings.of(UserPreferencesService.instance.current.language);
    final isId = strings.isId;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar with Back Button
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      Material(
                        color: palette.surface,
                        shape: CircleBorder(
                          side: BorderSide(color: palette.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: _isVerifying
                              ? null
                              : () => Navigator.of(context).pop(),
                          child: SizedBox(
                            width: 38,
                            height: 38,
                            child: Icon(
                              Icons.arrow_back_rounded,
                              color: palette.textPrimary,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isId ? 'VERIFIKASI EMAIL' : 'EMAIL VERIFICATION',
                        style: GoogleFonts.rajdhani(
                          color: palette.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Body Content
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: palette.border),
                        boxShadow: palette.cardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Shield / Mail Icon Badge
                          Center(
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.f1Red.withValues(
                                  alpha: palette.isLight ? 0.10 : 0.16,
                                ),
                                border: Border.all(
                                  color: AppColors.f1Red.withValues(alpha: 0.4),
                                ),
                              ),
                              child: const Icon(
                                Icons.mark_email_read_outlined,
                                color: AppColors.f1Red,
                                size: 28,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          Text(
                            isId
                                ? 'Masukkan Kode OTP 6 Digit'
                                : 'Enter 6-Digit OTP Code',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.rajdhani(
                              color: palette.textPrimary,
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              height: 1.08,
                            ),
                          ),
                          const SizedBox(height: 6),
                          RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: AppTextStyles.bodySm(
                                color: palette.textSecondary,
                              ).copyWith(height: 1.45),
                              children: [
                                TextSpan(
                                  text: isId
                                      ? 'Kami mengirim 6 digit kode ke '
                                      : 'We sent a 6-digit verification code to ',
                                ),
                                TextSpan(
                                  text: widget.email,
                                  style: AppTextStyles.bodySm(
                                    color: palette.textPrimary,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                                TextSpan(
                                  text: isId
                                      ? '.\nKode berlaku selama 5 menit.'
                                      : '.\nThe code expires in 5 minutes.',
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // 6 Digit OTP Input Row
                          Row(
                            children: List.generate(_otpLength, (i) {
                              final hasValue = _controllers[i].text.isNotEmpty;
                              final isFocused = _focusNodes[i].hasFocus;
                              final borderColor = _inlineError != null
                                  ? AppColors.error
                                  : (isFocused || hasValue
                                      ? AppColors.f1Red
                                      : palette.border);

                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: i == _otpLength - 1 ? 0 : 7,
                                  ),
                                  child: KeyboardListener(
                                    focusNode: _keyListenerNodes[i],
                                    onKeyEvent: (event) =>
                                        _handleBoxKeyEvent(i, event),
                                    child: TextField(
                                      controller: _controllers[i],
                                      focusNode: _focusNodes[i],
                                      enabled: !_isVerifying,
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      textInputAction: i == _otpLength - 1
                                          ? TextInputAction.done
                                          : TextInputAction.next,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      style: GoogleFonts.rajdhani(
                                        color: palette.textPrimary,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        height: 1.1,
                                      ),
                                      onChanged: (val) =>
                                          _handleBoxChanged(i, val),
                                      onSubmitted: (_) {
                                        if (i == _otpLength - 1 &&
                                            !_isVerifying) {
                                          _handleVerifyAndRegister(isId);
                                        }
                                      },
                                      decoration: InputDecoration(
                                        counterText: '',
                                        filled: true,
                                        fillColor: palette.surfaceLow,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide(
                                            color: borderColor,
                                            width: hasValue ? 1.4 : 1.0,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: const BorderSide(
                                            color: AppColors.f1Red,
                                            width: 1.8,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),

                          if (_inlineError != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.error.withValues(alpha: 0.13),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      AppColors.error.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: AppColors.error,
                                    size: 17,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _inlineError!,
                                      style: AppTextStyles.bodySm(
                                        color: palette.textPrimary,
                                      ).copyWith(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 20),

                          // Primary Button: Verifikasi & Buat Akun
                          SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _isVerifying
                                  ? null
                                  : () => _handleVerifyAndRegister(isId),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.f1Red,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              child: _isVerifying
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      isId
                                          ? 'Verifikasi & Buat Akun'
                                          : 'Verify & Create Account',
                                      style: AppTextStyles.labelMd(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ).copyWith(fontSize: 14.5),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Resend Code Button with 60s Countdown
                          Center(
                            child: _secondsRemaining > 0
                                ? Text(
                                    isId
                                        ? 'Kirim ulang kode dalam ${_formatCountdown(_secondsRemaining)}'
                                        : 'Resend code in ${_formatCountdown(_secondsRemaining)}',
                                    style: AppTextStyles.telemetrySm(
                                      color: palette.textMuted,
                                    ).copyWith(fontSize: 12),
                                  )
                                : TextButton.icon(
                                    onPressed: _isResending
                                        ? null
                                        : () => _handleResend(isId),
                                    icon: _isResending
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.f1Red,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.refresh_rounded,
                                            size: 16,
                                          ),
                                    label: Text(
                                      isId
                                          ? 'Kirim Ulang Kode'
                                          : 'Resend Code',
                                      style: AppTextStyles.labelMd(
                                        color: palette.linkAccent,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                          ),

                          const SizedBox(height: 6),
                          Text(
                            isId
                                ? 'Tidak menerima email? Cek folder Spam atau tekan tombol kembali untuk memperbaiki alamat email.'
                                : "Didn't receive the email? Check your Spam folder or go back to update your email address.",
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodySm(
                              color: palette.textMuted,
                            ).copyWith(fontSize: 11.2, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
