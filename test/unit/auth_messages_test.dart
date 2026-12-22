import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/services/auth_service.dart';

void main() {
  group('AuthService.messageFor', () {
    const cases = {
      'email-already-in-use': 'Email sudah terdaftar',
      'invalid-email': 'Format email tidak valid',
      'weak-password': 'Kata sandi terlalu lemah (minimal 6 karakter)',
      'user-not-found': 'Email atau kata sandi salah',
      'wrong-password': 'Email atau kata sandi salah',
      'invalid-credential': 'Email atau kata sandi salah',
      'network-request-failed': 'Tidak ada koneksi internet',
      'too-many-requests': 'Terlalu banyak percobaan, coba lagi nanti',
    };

    cases.forEach((code, message) {
      test('kode $code', () {
        final error = fb.FirebaseAuthException(code: code);
        expect(AuthService.messageFor(error), message);
      });
    });

    test('kode tidak dikenal memakai pesan umum', () {
      final error = fb.FirebaseAuthException(code: 'unknown-code');
      expect(AuthService.messageFor(error), 'Autentikasi gagal');
    });
  });
}
