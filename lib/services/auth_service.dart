import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';

/// Lightweight wrapper around Firebase User to simplify unit & widget testing.
class AuthUser {
  final String uid;
  final String? email;

  const AuthUser({
    required this.uid,
    this.email,
  });
}

class AuthService {
  bool get _hasFirebase => Firebase.apps.isNotEmpty;
  fb.FirebaseAuth get _auth => fb.FirebaseAuth.instance;

  // Local fallback session when Firebase is not yet configured via FlutterFire.
  AuthUser? _localUser;
  final Map<String, String> _localPasswords = {};

  AuthUser? get currentUser =>
      _hasFirebase ? _toAuthUser(_auth.currentUser) : _localUser;

  Stream<AuthUser?> authStateChanges() {
    if (!_hasFirebase) return Stream.value(_localUser);
    return _auth.authStateChanges().map(_toAuthUser);
  }

  Future<AuthUser> register(String email, String password) async {
    if (!_hasFirebase) {
      if (_localPasswords.containsKey(email)) {
        throw fb.FirebaseAuthException(code: 'email-already-in-use');
      }
      _localPasswords[email] = password;
      return _localUser = AuthUser(uid: 'local-$email', email: email);
    }
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _toAuthUser(cred.user)!;
  }

  Future<AuthUser> login(String email, String password) async {
    if (!_hasFirebase) {
      final saved = _localPasswords[email];
      if (saved != null && saved != password) {
        throw fb.FirebaseAuthException(code: 'wrong-password');
      }
      _localPasswords[email] = password;
      return _localUser = AuthUser(uid: 'local-$email', email: email);
    }
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _toAuthUser(cred.user)!;
  }

  Future<void> logout() async {
    if (!_hasFirebase) {
      _localUser = null;
      return;
    }
    await _auth.signOut();
  }

  Future<void> sendPasswordReset(String email) async {
    if (!_hasFirebase) return;
    await _auth.sendPasswordResetEmail(email: email);
  }

  static AuthUser? _toAuthUser(fb.User? user) {
    return user == null ? null : AuthUser(uid: user.uid, email: user.email);
  }

  static String messageFor(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter)';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan, coba lagi nanti';
      default:
        return e.message ?? 'Autentikasi gagal';
    }
  }
}
