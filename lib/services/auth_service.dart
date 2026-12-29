import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import 'firebase_bootstrap.dart';
import 'firestore_service.dart';
import 'user_preferences_service.dart';

class AuthException implements Exception {
  final String message;
  final String? code;

  const AuthException(this.message, {this.code});

  @override
  String toString() => code != null ? '$message [$code]' : message;
}

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  FirebaseAuth get _auth {
    if (!FirebaseBootstrap.isInitialized) {
      throw const AuthException(
        'Firebase belum dikonfigurasi. Periksa `firebase_options.dart`.',
        code: 'firebase-not-initialized',
      );
    }
    return FirebaseAuth.instance;
  }

  User? get currentUser {
    if (!FirebaseBootstrap.isInitialized) return null;
    return FirebaseAuth.instance.currentUser;
  }

  Stream<User?> get authStateChanges {
    if (!FirebaseBootstrap.isInitialized) {
      return const Stream<User?>.empty();
    }
    return FirebaseAuth.instance.authStateChanges();
  }

  /// Login menggunakan **Email** ATAU **Username** + Password.
  ///
  /// Jika input mengandung `@`, langsung login via Firebase Auth.
  /// Jika tidak mengandung `@`, cari email di koleksi `usernames/{username}`
  /// (atau fallback query `users` where `username == input`).
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final identifier = email.trim();
    String resolvedEmail = identifier;

    if (!identifier.contains('@')) {
      final normalizedUsername =
          identifier.replaceFirst(RegExp(r'^@'), '').toLowerCase();
      if (normalizedUsername.isEmpty) {
        throw const AuthException(
          'Masukkan email atau username yang valid.',
          code: 'invalid-identifier',
        );
      }

      try {
        final db = FirebaseFirestore.instance;
        final usernameDoc =
            await db.collection('usernames').doc(normalizedUsername).get();
        if (usernameDoc.exists) {
          resolvedEmail =
              ((usernameDoc.data()?['email'] as String?) ?? '').trim();
        } else {
          final querySnap = await db
              .collection('users')
              .where('username', isEqualTo: normalizedUsername)
              .limit(1)
              .get();
          if (querySnap.docs.isNotEmpty) {
            resolvedEmail =
                ((querySnap.docs.first.data()['email'] as String?) ?? '')
                    .trim();
          }
        }
      } on FirebaseException catch (e) {
        debugPrint('[AuthService.signIn] Username lookup failed: ${e.code}');
        throw AuthException(_mapFirebaseError(e), code: e.code);
      }

      if (resolvedEmail.isEmpty) {
        throw AuthException(
          'Username "@$normalizedUsername" tidak ditemukan. Periksa kembali atau masuk dengan email.',
          code: 'username-not-found',
        );
      }
    }

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: resolvedEmail,
        password: password,
      );
      final uid = cred.user?.uid;
      if (uid != null && uid.isNotEmpty) {
        await UserPreferencesService.instance.loadProfileFromFirestore(
          uid,
          force: true,
        );
      }
      return cred;
    } on FirebaseAuthException catch (e) {
      debugPrint(
        '[AuthService.signIn] FirebaseAuthException: ${e.code} - ${e.message}',
      );
      throw AuthException(_mapAuthError(e), code: e.code);
    } on FirebaseException catch (e) {
      debugPrint(
        '[AuthService.signIn] FirebaseException: ${e.code} - ${e.message}',
      );
      throw AuthException(_mapFirebaseError(e), code: e.code);
    }
  }

  /// Validasi format username (3–20 karakter, huruf kecil/angka/underscore).
  static bool isValidUsername(String raw) {
    final cleaned = raw.trim().toLowerCase();
    return RegExp(r'^[a-z0-9_]{3,20}$').hasMatch(cleaned);
  }

  /// Mendaftarkan akun baru beserta validasi & mapping `usernames/{username}` di Firestore.
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
    String? username,
  }) async {
    final normalizedUsername = (username ?? '').trim().toLowerCase();
    if (normalizedUsername.isNotEmpty) {
      if (!isValidUsername(normalizedUsername)) {
        throw const AuthException(
          'Username harus 3–20 karakter (huruf kecil, angka, atau underscore tanpa spasi).',
          code: 'invalid-username',
        );
      }
      try {
        final existing = await FirebaseFirestore.instance
            .collection('usernames')
            .doc(normalizedUsername)
            .get();
        if (existing.exists) {
          throw AuthException(
            'Username "@$normalizedUsername" sudah digunakan. Pilih username lain.',
            code: 'username-already-in-use',
          );
        }
      } on AuthException {
        rethrow;
      } on FirebaseException catch (e) {
        debugPrint('[AuthService.register] Username check error: ${e.code}');
      }
    }

    UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint(
        '[AuthService.register] FirebaseAuthException: ${e.code} - ${e.message}',
      );
      throw AuthException(_mapAuthError(e), code: e.code);
    } on FirebaseException catch (e) {
      debugPrint(
        '[AuthService.register] FirebaseException: ${e.code} - ${e.message}',
      );
      throw AuthException(_mapFirebaseError(e), code: e.code);
    }

    final user = credential.user;
    if (user != null) {
      final trimmedName = name.trim();
      final trimmedEmail = email.trim();
      try {
        await user.updateDisplayName(trimmedName);
      } on FirebaseAuthException catch (e) {
        debugPrint(
          '[AuthService.register] updateDisplayName failed: ${e.code} - ${e.message}',
        );
        throw AuthException(
          'Akun dibuat, namun gagal memperbarui nama tampilan: ${_mapAuthError(e)}',
          code: e.code,
        );
      }

      try {
        await FirestoreService.instance.createUserProfile(
          UserProfile(
            uid: user.uid,
            name: trimmedName,
            email: trimmedEmail,
          ),
        );
        if (normalizedUsername.isNotEmpty) {
          final db = FirebaseFirestore.instance;
          await db.collection('users').doc(user.uid).set(
            {
              'username': normalizedUsername,
              'displayName': trimmedName,
            },
            SetOptions(merge: true),
          );
          await db.collection('usernames').doc(normalizedUsername).set(
            {
              'email': trimmedEmail,
              'uid': user.uid,
              'createdAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
        }
      } on FirebaseException catch (e) {
        debugPrint(
          '[AuthService.register] createUserProfile failed: ${e.code} - ${e.message}',
        );
        throw AuthException(
          'Akun dibuat, namun gagal menyimpan profil ke Firestore: ${_mapFirebaseError(e)}',
          code: e.code,
        );
      }
    }

    return credential;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      debugPrint('[AuthService.resetPassword] FirebaseAuthException: ${e.code} - ${e.message}');
      throw AuthException(_mapAuthError(e), code: e.code);
    } on FirebaseException catch (e) {
      debugPrint('[AuthService.resetPassword] FirebaseException: ${e.code} - ${e.message}');
      throw AuthException(_mapFirebaseError(e), code: e.code);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _auth.currentUser;
      final email = user?.email;
      if (user == null || email == null) {
        throw const AuthException(
          'Sesi login tidak ditemukan. Silakan masuk ulang.',
          code: 'no-current-user',
        );
      }

      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      debugPrint('[AuthService.changePassword] FirebaseAuthException: ${e.code} - ${e.message}');
      throw AuthException(_mapAuthError(e), code: e.code);
    } on FirebaseException catch (e) {
      debugPrint('[AuthService.changePassword] FirebaseException: ${e.code} - ${e.message}');
      throw AuthException(_mapFirebaseError(e), code: e.code);
    }
  }

  /// Auto-restore profil & preferensi user dari Firestore bila sesi Firebase Auth masih aktif.
  Future<void> restoreSessionProfile({bool throwOnError = false}) async {
    await UserPreferencesService.instance.loadLocal();
    if (!FirebaseBootstrap.isInitialized) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.uid.isEmpty) return;
    await UserPreferencesService.instance.loadProfileFromFirestore(
      user.uid,
      force: true,
      throwOnError: throwOnError,
    );
  }

  Future<void> signOut() async {
    if (!FirebaseBootstrap.isInitialized) return;
    await FirebaseAuth.instance.signOut();
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid. [${e.code}]';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan. [${e.code}]';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah. [${e.code}]';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login. [${e.code}]';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter). [${e.code}]';
      case 'operation-not-allowed':
        return 'Metode login Email/Password belum diaktifkan di Firebase Console. [${e.code}]';
      case 'configuration-not-found':
        return 'Konfigurasi Firebase Auth belum aktif. Aktifkan Authentication di Firebase Console. [${e.code}]';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba beberapa saat lagi. [${e.code}]';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet atau koneksi ke Firebase terputus. [${e.code}]';
      case 'requires-recent-login':
        return 'Silakan login ulang sebelum mengubah password. [${e.code}]';
      case 'channel-error':
        return 'Input tidak boleh kosong atau kanal platform bermasalah. [${e.code}]';
      default:
        final detail = (e.message != null && e.message!.trim().isNotEmpty)
            ? e.message!.trim()
            : 'Terjadi kesalahan autentikasi.';
        return '$detail [${e.code}]';
    }
  }

  String _mapFirebaseError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Akses Firestore ditolak. Periksa Firestore Security Rules. [${e.code}]';
      case 'unavailable':
        return 'Layanan Firebase/Firestore sedang tidak tersedia. [${e.code}]';
      case 'not-found':
        return 'Dokumen atau database Firestore tidak ditemukan. [${e.code}]';
      case 'unauthenticated':
        return 'Sesi autentikasi tidak valid untuk mengakses Firestore. [${e.code}]';
      default:
        final detail = (e.message != null && e.message!.trim().isNotEmpty)
            ? e.message!.trim()
            : 'Terjadi kesalahan layanan Firebase.';
        return '$detail [${e.code}]';
    }
  }
}
