import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/user.dart';
import 'package:kebiasaanku/state/account_state.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeAuthService auth;
  late FakeProfileService profiles;
  late AccountState state;

  const profile = User(
    name: 'Fauzan',
    nim: '22A0000001',
    email: 'fauzan@mail.com',
    age: 20,
    role: 'Mahasiswa',
  );
  const uid = 'uid-fauzan@mail.com';

  setUp(() {
    auth = FakeAuthService();
    profiles = FakeProfileService();
    state = makeAccount(auth: auth, profiles: profiles);
  });

  group('AccountState', () {
    test('register berhasil menyimpan profil dan login', () async {
      final error = await state.register(profile, 'rahasia1');
      expect(error, isNull);
      expect(state.currentUser, profile);
      expect(profiles.store[uid], profile);
      expect(state.activities.first, contains('Registrasi'));
    });

    test('register gagal ketika email sudah terdaftar', () async {
      auth.errorCode = 'email-already-in-use';
      final error = await state.register(profile, 'rahasia1');
      expect(error, 'Email sudah terdaftar');
      expect(state.currentUser, isNull);
    });

    test('login gagal dengan kata sandi salah', () async {
      auth.errorCode = 'wrong-password';
      final error = await state.login('fauzan@mail.com', 'salah');
      expect(error, 'Email atau kata sandi salah');
      expect(state.isLoggedIn, isFalse);
    });

    test('updateProfile mengubah state dan memicu assert jika nama kosong', () async {
      profiles.store[uid] = profile;
      await state.login('fauzan@mail.com', 'rahasia1');

      state.updateProfile(name: 'Fauzan Baru', age: 21);
      expect(state.currentUser?.name, 'Fauzan Baru');
      expect(profiles.updates.last['age'], 21);

      expect(
        () => state.updateProfile(name: '   ', age: 21),
        throwsAssertionError,
      );
    });

    test('riwayat aktivitas dibatasi 20 entri terbaru', () {
      for (var i = 0; i < 25; i++) {
        state.recordActivity('aktivitas $i');
      }
      expect(state.activities.length, 20);
      expect(state.activities.first, contains('aktivitas 24'));
    });
  });
}
