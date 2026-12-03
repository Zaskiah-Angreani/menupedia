import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_options.dart';
import '../models/user_data.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// ID restoran milik akun admin_resto yang sedang login (null untuk role lain).
  static String? restaurantId;

  /// Buat email admin resto dari nama restoran: e.g. "Ayam Nusantara" -> "ayamnusantara@menupedia.com".
  static String buildAdminRestoEmail(
    String restaurantName, {
    int? fallbackNumber,
  }) {
    final slug = restaurantName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
    final localPart =
        slug.isNotEmpty ? slug : 'resto${fallbackNumber ?? 1}';
    return '$localPart@menupedia.com';
  }

  /// Buat password default admin resto berdasarkan nomor resto: e.g. 11 -> "adminresto11".
  static String buildAdminRestoPassword(int restaurantNumber) =>
      'adminresto$restaurantNumber';

  /// Buat akun admin_resto di Firebase Auth + Firestore tanpa mengganti sesi login admin utama.
  Future<void> createAdminRestoAccount({
    required String restaurantId,
    required String restaurantName,
    required String email,
    required String password,
  }) async {
    final appName = 'admin_resto_${DateTime.now().microsecondsSinceEpoch}';
    final secondaryApp = await Firebase.initializeApp(
      name: appName,
      options: DefaultFirebaseOptions.currentPlatform,
    );

    final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
    final secondaryDb = FirebaseFirestore.instanceFor(app: secondaryApp);

    try {
      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );

      try {
        await secondaryDb.collection('users').doc(cred.user!.uid).set({
          'name': 'Admin ${restaurantName.trim()}',
          'email': email.trim().toLowerCase(),
          'phone': '',
          'city': '',
          'role': 'admin_resto',
          'restaurantId': restaurantId,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        // Rollback user Auth yang baru dibuat jika penulisan Firestore gagal.
        try {
          await cred.user?.delete();
        } catch (_) {}
        rethrow;
      }
    } finally {
      try {
        await secondaryAuth.signOut();
      } catch (_) {}
      try {
        await secondaryApp.delete();
      } catch (_) {}
    }
  }

  /// Daftar akun baru di Firebase Auth + simpan profil di Firestore.
  Future<void> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'phone': phone,
      'city': '',
      'role': 'user',
      'restaurantId': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Login, isi UserData, lalu kembalikan role ("user" / "admin" / "admin_resto").
  Future<String> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return await loadUserData(cred.user!.uid);
  }

  /// Ambil data user dari Firestore dan isi ke UserData.
  /// splash screen untuk user yang sudah login.
  Future<String> loadUserData(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    final data = doc.data() ?? {};
    UserData.name = data['name'] ?? '';
    UserData.email = data['email'] ?? '';
    UserData.phone = data['phone'] ?? '';
    UserData.city = data['city'] ?? '';
    UserData.password = ''; // Firebase tidak memberikan password
    restaurantId = data['restaurantId'] as String?;
    return data['role'] ?? 'user';
  }

  Future<void> logout() async {
    await _auth.signOut();
    UserData.name = '';
    UserData.email = '';
    UserData.password = '';
    UserData.phone = '';
    UserData.city = '';
    restaurantId = null;
  }

  /// Simpan perubahan profil ke Firestore dan UserData.
  Future<void> updateProfile({
    required String name,
    required String phone,
    required String city,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _db.collection('users').doc(uid).update({
      'name': name,
      'phone': phone,
      'city': city,
    });

    UserData.name = name;
    UserData.phone = phone;
    UserData.city = city;
  }

  static String errorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login.';
      case 'weak-password':
        return 'Password terlalu lemah.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Terjadi kesalahan: ${e.message}';
    }
  }
}