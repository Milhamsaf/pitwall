import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';

/// Mengelola inisialisasi Firebase menggunakan `DefaultFirebaseOptions`.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _isInitialized = false;

  /// Bernilai `true` apabila Firebase sudah berhasil diinisialisasi.
  /// Jika gagal, aplikasi tetap berjalan dalam mode demo tanpa crash.
  static bool get isInitialized => _isInitialized;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _isInitialized = true;
    } catch (e) {
      _isInitialized = false;
      debugPrint(
        '[FirebaseBootstrap] Gagal menginisialisasi Firebase. '
        'Detail: $e',
      );
    }
  }
}
