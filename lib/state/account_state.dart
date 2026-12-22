import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import '../messaging/messaging_service.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

class AccountState extends ChangeNotifier {
  AccountState({
    AuthService? auth,
    ProfileService? profiles,
    Future<String?> Function()? tokenProvider,
  })  : _auth = auth ?? AuthService(),
        _profiles = profiles ?? ProfileService(),
        _tokenProvider = tokenProvider ?? getDeviceToken;

  final AuthService _auth;
  final ProfileService _profiles;
  final Future<String?> Function() _tokenProvider;

  final List<String> _activities = [];
  User? _currentUser;

  User? get currentUser => _currentUser;
  String? get currentUid => _auth.currentUser?.uid;
  bool get isLoggedIn => _currentUser != null;
  List<String> get activities => List.unmodifiable(_activities);

  /// Called before runApp() so an active Firebase session has profile data.
  Future<void> restoreSession() async {
    final authUser = _auth.currentUser;
    if (authUser == null) return;
    _currentUser = await _loadProfile(authUser);
    _saveDeviceToken(authUser.uid);
  }

  Future<User> _loadProfile(AuthUser authUser) async {
    try {
      final profile = await _profiles.get(authUser.uid);
      if (profile != null) return profile;
    } catch (_) {}
    final email = authUser.email ?? '-';
    return User(
      name: email,
      nim: '-',
      email: email,
      age: 18,
      role: 'Mahasiswa',
    );
  }

  Future<void> _saveDeviceToken(String uid) async {
    final token = await _tokenProvider();
    if (token == null) return;
    try {
      await _profiles.update(uid, {'fcmToken': token});
    } catch (_) {}
  }

  Future<String?> register(User profile, String password) async {
    try {
      final authUser = await _auth.register(profile.email, password);
      await _profiles.save(authUser.uid, profile);
      _currentUser = profile;
      _addActivity('Registrasi akun baru (${profile.email})');
      notifyListeners();
      _saveDeviceToken(authUser.uid);
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return AuthService.messageFor(e);
    } catch (e) {
      await _auth.logout();
      return 'Terjadi kesalahan: $e';
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      final authUser = await _auth.login(email, password);
      _currentUser = await _loadProfile(authUser);
      _addActivity('Login berhasil ($email)');
      notifyListeners();
      _saveDeviceToken(authUser.uid);
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return AuthService.messageFor(e);
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    }
  }

  Future<void> logout() async {
    final email = _currentUser?.email;
    await _auth.logout();
    _addActivity('Logout ($email)');
    _currentUser = null;
    notifyListeners();
  }

  void updateProfile({required String name, required int age}) {
    assert(name.trim().isNotEmpty, 'Nama tidak boleh kosong');
    final current = _currentUser;
    final uid = _auth.currentUser?.uid;
    if (current == null || uid == null) return;

    _currentUser = current.copyWith(name: name, age: age);
    _addActivity('Profil diperbarui');
    notifyListeners();

    _profiles.update(uid, {'name': name, 'age': age}).catchError(
      (Object e) {
        if (kDebugMode) debugPrint('Gagal menyimpan profil: $e');
      },
    );
  }

  Future<String?> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordReset(email);
      _addActivity('Permintaan reset kata sandi ($email)');
      notifyListeners();
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return AuthService.messageFor(e);
    } catch (e) {
      return 'Gagal mengirim tautan reset: $e';
    }
  }

  void recordActivity(String message) {
    _addActivity(message);
    notifyListeners();
  }

  void _addActivity(String message) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    _activities.insert(0, '[$hh:$mm] $message');
    if (_activities.length > 20) _activities.removeLast();
  }
}
