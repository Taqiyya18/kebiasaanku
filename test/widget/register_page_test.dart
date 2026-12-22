import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/pages/register_page.dart';
import '../helpers/fakes.dart';

Future<void> fillForm(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('register_name')), 'Ahmad Fauzan');
  await tester.enterText(find.byKey(const Key('register_nim')), '22A0000001');
  await tester.enterText(find.byKey(const Key('register_email')), 'fauzan@mail.com');
  await tester.enterText(find.byKey(const Key('register_password')), 'Rahasia123');
}

void main() {
  late FakeAuthService auth;
  late FakeProfileService profiles;

  setUp(() {
    auth = FakeAuthService();
    profiles = FakeProfileService();
  });

  Future<void> openRegister(WidgetTester tester) async {
    final account = makeAccount(auth: auth, profiles: profiles);
    await tester.pumpWidget(
      buildTestApp(home: launcher(const RegisterPage()), account: account),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('form kosong gagal validasi dan tidak mendaftar', (tester) async {
    await openRegister(tester);

    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pumpAndSettle();

    final form = tester.state<FormState>(find.byType(Form));
    expect(form.validate(), isFalse);
    expect(find.byType(RegisterPage), findsOneWidget);
    expect(auth.signedIn, isNull);
  });

  testWidgets('data valid mendaftar dan menutup halaman', (tester) async {
    await openRegister(tester);

    await fillForm(tester);
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pumpAndSettle();

    expect(auth.signedIn?.email, 'fauzan@mail.com');
    expect(profiles.store['uid-fauzan@mail.com']?.name, 'Ahmad Fauzan');
    expect(find.byType(RegisterPage), findsNothing);
  });

  testWidgets('email sudah terdaftar menampilkan pesan', (tester) async {
    auth.errorCode = 'email-already-in-use';
    await openRegister(tester);

    await fillForm(tester);
    await tester.tap(find.byKey(const Key('register_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Email sudah terdaftar'), findsOneWidget);
    expect(find.byType(RegisterPage), findsOneWidget);
  });
}
