import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'firebase_bootstrap.dart';

/// Model satu dokumen laporan bug / feedback di koleksi Firestore `bug_reports`.
class BugReportItem {
  final String id;
  final String uid;
  final String authorName;
  final String authorEmail;
  final String category; // 'Bug' | 'Wrong Data' | 'UI/UX' | 'Feature Idea'
  final String title;
  final String description;
  final String platform;
  final String appVersion;
  final String status; // 'open' | 'in_review' | 'resolved'
  final bool emailSent;
  final bool isEdited;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const BugReportItem({
    required this.id,
    required this.uid,
    required this.authorName,
    required this.authorEmail,
    required this.category,
    required this.title,
    required this.description,
    required this.platform,
    required this.appVersion,
    required this.status,
    required this.emailSent,
    required this.isEdited,
    required this.createdAt,
    this.updatedAt,
  });

  factory BugReportItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final createdTs = data['createdAt'];
    final updatedTs = data['updatedAt'];
    return BugReportItem(
      id: doc.id,
      uid: (data['uid'] as String?) ?? '',
      authorName: (data['authorName'] as String?)?.trim().isNotEmpty == true
          ? (data['authorName'] as String).trim()
          : 'Paddock Member',
      authorEmail: (data['authorEmail'] as String?) ?? '',
      category: (data['category'] as String?)?.trim().isNotEmpty == true
          ? (data['category'] as String).trim()
          : 'Bug',
      title: (data['title'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      platform: (data['platform'] as String?) ?? 'Unknown',
      appVersion: (data['appVersion'] as String?) ?? BugReportService.appVersion,
      status: (data['status'] as String?) ?? 'open',
      emailSent: data['emailSent'] == true,
      isEdited: data['isEdited'] == true,
      createdAt: createdTs is Timestamp ? createdTs.toDate() : DateTime.now(),
      updatedAt: updatedTs is Timestamp ? updatedTs.toDate() : null,
    );
  }
}

/// Hasil pengiriman laporan baru (status simpan Firestore + status email Web3Forms).
class BugReportSubmitResult {
  final String reportId;
  final bool emailDelivered;
  final String? emailNotice;

  const BugReportSubmitResult({
    required this.reportId,
    required this.emailDelivered,
    this.emailNotice,
  });
}

/// Service CRUD penuh untuk koleksi Firestore `bug_reports` + pengiriman salinan
/// otomatis ke email developer via Web3Forms API (aman untuk Web Chrome & Android APK).
class BugReportService {
  BugReportService._();

  static final BugReportService instance = BugReportService._();

  /// Access Key Web3Forms dibaca dari `--dart-define=WEB3FORMS_KEY=...`
  /// agar tidak pernah hardcoded di repository GitHub.
  static const String web3FormsAccessKey = String.fromEnvironment(
    'WEB3FORMS_KEY',
    defaultValue: '',
  );

  static const String web3FormsEndpoint = 'https://api.web3forms.com/submit';
  static const String appVersion = '1.6.1';
  static const String _collection = 'bug_reports';
  static const Duration _httpTimeout = Duration(seconds: 10);

  static const List<String> categories = [
    'Bug',
    'Wrong Data',
    'UI/UX',
    'Feature Idea',
  ];

  /// Deteksi platform aman untuk Web Chrome & Android APK tanpa `dart:io`.
  static String detectPlatformLabel() {
    if (kIsWeb) return 'Web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Android';
      case TargetPlatform.iOS:
        return 'iOS';
      case TargetPlatform.windows:
        return 'Windows';
      case TargetPlatform.macOS:
        return 'macOS';
      case TargetPlatform.linux:
        return 'Linux';
      case TargetPlatform.fuchsia:
        return 'Fuchsia';
    }
  }

  static bool get hasConfiguredWeb3FormsKey =>
      web3FormsAccessKey.trim().isNotEmpty;

  FirebaseFirestore get _db {
    if (!FirebaseBootstrap.isInitialized) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'firebase-not-initialized',
        message: 'Firebase belum diinisialisasi.',
      );
    }
    return FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> get _reportsRef =>
      _db.collection(_collection);

  User _requireAuthUser() {
    if (!FirebaseBootstrap.isInitialized) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'firebase-not-initialized',
        message: 'Firebase belum diinisialisasi.',
      );
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unauthenticated',
        message: 'Silakan login terlebih dahulu untuk mengirim laporan.',
      );
    }
    return user;
  }

  /// READ: Stream real-time seluruh riwayat laporan milik user [uid].
  /// Memakai single-field `.where('uid', isEqualTo: uid)` dan diurutkan di sisi klien
  /// agar tidak membutuhkan composite index Firestore baru.
  Stream<List<BugReportItem>> streamUserReports(String uid) {
    if (!FirebaseBootstrap.isInitialized || uid.trim().isEmpty) {
      return Stream<List<BugReportItem>>.value(const <BugReportItem>[]);
    }

    return _reportsRef
        .where('uid', isEqualTo: uid.trim())
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(BugReportItem.fromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// CREATE: Simpan laporan baru ke `bug_reports` di Firestore, lalu kirim salinan
  /// otomatis ke email developer melalui Web3Forms API.
  Future<BugReportSubmitResult> submitReport({
    required String authorName,
    required String authorEmail,
    required String category,
    required String title,
    required String description,
  }) async {
    final user = _requireAuthUser();
    final trimmedTitle = title.trim();
    final trimmedDesc = description.trim();
    if (trimmedTitle.isEmpty) {
      throw Exception('Judul laporan tidak boleh kosong.');
    }
    if (trimmedDesc.isEmpty) {
      throw Exception('Deskripsi laporan tidak boleh kosong.');
    }

    final resolvedCategory =
        category.trim().isNotEmpty ? category.trim() : 'Bug';
    final resolvedName =
        authorName.trim().isNotEmpty ? authorName.trim() : 'Paddock Member';
    final resolvedEmail = authorEmail.trim().isNotEmpty
        ? authorEmail.trim()
        : (user.email ?? 'noreply@pitwall.app');
    final platform = detectPlatformLabel();

    final docRef = await _reportsRef.add({
      'uid': user.uid,
      'authorName': resolvedName,
      'authorEmail': resolvedEmail,
      'category': resolvedCategory,
      'title': trimmedTitle,
      'description': trimmedDesc,
      'platform': platform,
      'appVersion': appVersion,
      'status': 'open',
      'emailSent': false,
      'isEdited': false,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    final emailResult = await _sendViaWeb3Forms(
      reportId: docRef.id,
      authorName: resolvedName,
      authorEmail: resolvedEmail,
      category: resolvedCategory,
      title: trimmedTitle,
      description: trimmedDesc,
      platform: platform,
    );

    if (emailResult.$1) {
      try {
        await docRef.update({'emailSent': true});
      } catch (_) {}
    }

    return BugReportSubmitResult(
      reportId: docRef.id,
      emailDelivered: emailResult.$1,
      emailNotice: emailResult.$2,
    );
  }

  /// UPDATE: Perbarui kategori, judul, dan deskripsi laporan milik sendiri.
  Future<void> updateReport({
    required String reportId,
    required String category,
    required String title,
    required String description,
  }) async {
    _requireAuthUser();
    final trimmedTitle = title.trim();
    final trimmedDesc = description.trim();
    if (trimmedTitle.isEmpty || trimmedDesc.isEmpty) {
      throw Exception('Judul dan deskripsi laporan tidak boleh kosong.');
    }
    final resolvedCategory =
        category.trim().isNotEmpty ? category.trim() : 'Bug';

    await _reportsRef.doc(reportId).update({
      'category': resolvedCategory,
      'title': trimmedTitle,
      'description': trimmedDesc,
      'isEdited': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// DELETE: Hapus laporan milik sendiri dari koleksi `bug_reports`.
  Future<void> deleteReport(String reportId) async {
    _requireAuthUser();
    await _reportsRef.doc(reportId).delete();
  }

  Future<(bool, String?)> _sendViaWeb3Forms({
    required String reportId,
    required String authorName,
    required String authorEmail,
    required String category,
    required String title,
    required String description,
    required String platform,
  }) async {
    if (!hasConfiguredWeb3FormsKey) {
      return (
        false,
        'WEB3FORMS_KEY belum disetel (--dart-define=WEB3FORMS_KEY=...); laporan tetap tersimpan di Firestore.',
      );
    }

    try {
      final body = <String, dynamic>{
        'access_key': web3FormsAccessKey.trim(),
        'subject': '[PitWall v$appVersion] [$category] $title',
        'from_name': 'PitWall App ($authorName)',
        'name': authorName,
        'email': authorEmail,
        'message': '''
PitWall Bug Report & Feedback
-----------------------------
Report ID : $reportId
Category  : $category
Title     : $title
Platform  : $platform
Version   : v$appVersion
Reporter  : $authorName ($authorEmail)

Description:
$description
''',
      };

      final response = await http
          .post(
            Uri.parse(web3FormsEndpoint),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(_httpTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['success'] == true) {
          return (true, null);
        }
        final msg = (decoded is Map<String, dynamic>)
            ? (decoded['message']?.toString() ?? 'Web3Forms error')
            : 'Web3Forms error';
        return (false, msg);
      }
      return (false, 'HTTP ${response.statusCode}');
    } on TimeoutException {
      return (false, 'Timeout saat mengirim salinan email');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[BugReportService._sendViaWeb3Forms] $e');
      }
      return (false, '$e');
    }
  }

  static String formatError(Object error) {
    if (error is FirebaseException) {
      final msg = (error.message ?? '').trim();
      return msg.isNotEmpty ? '[${error.code}] $msg' : '[${error.code}]';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}
