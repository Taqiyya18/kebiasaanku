import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/user.dart';
import 'package:kebiasaanku/pages/edit_profile_page.dart';
import 'package:kebiasaanku/state/account_state.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeProfileService profiles;
  late AccountState account;

  setUp(() async {
    profiles = FakeProfileService();
    profiles.store['uid-fauzan@mail.com'] = const User(
      name: 'Fauzan',
      nim: '22A0000001',
      email: 'fauzan@mail.com',
      age: 20,
      role: 'Mahasiswa',
    );
    account = makeAccount(profiles: profiles);
    await account.login('fauzan@mail.com', 'rahasia1');
  });

  Future<void> openEdit(WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestApp(home: launcher(const EditProfilePage()), account: account),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('form terisi dengan data profil saat ini', (tester) async {
    await openEdit(tester);
    expect(find.text('Fauzan'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
  });

  testWidgets('menyimpan perubahan ke state dan Firestore', (tester) async {
    await openEdit(tester);

    await tester.enterText(find.byKey(const Key('edit_name')), 'Fauzan Baru');
    await tester.enterText(find.byKey(const Key('edit_age')), '22');
    await tester.tap(find.byKey(const Key('edit_save')));
    await tester.pumpAndSettle();

    expect(account.currentUser?.name, 'Fauzan Baru');
    expect(account.currentUser?.age, 22);
    expect(profiles.updates.last['age'], 22);
    expect(find.byType(EditProfilePage), findsNothing);
  });

  testWidgets('usia di luar rentang ditolak', (tester) async {
    await openEdit(tester);

    await tester.enterText(find.byKey(const Key('edit_age')), '10');
    await tester.tap(find.byKey(const Key('edit_save')));
    await tester.pumpAndSettle();

    expect(find.text('Usia harus antara 17 dan 100'), findsOneWidget);
    expect(account.currentUser?.age, 20);
  });
}
