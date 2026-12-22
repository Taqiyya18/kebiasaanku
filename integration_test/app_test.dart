import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kebiasaanku/pages/home_page.dart';
import 'package:kebiasaanku/pages/welcome_page.dart';
import 'package:kebiasaanku/state/account_state.dart';
import 'package:kebiasaanku/state/theme_state.dart';
import 'package:provider/provider.dart';
import '../test/helpers/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'alur end-to-end: registrasi, tambah kebiasaan, centang harian, dan logout',
    (tester) async {
      final account = makeAccount();
      final habits = makeHabitState();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: account),
            ChangeNotifierProvider.value(
              value: ThemeState(FakeSettingsStorage()),
            ),
            ChangeNotifierProvider.value(value: habits),
          ],
          child: MaterialApp(
            home: Consumer<AccountState>(
              builder: (context, state, child) {
                return state.isLoggedIn
                    ? const HomePage()
                    : const WelcomePage();
              },
            ),
          ),
        ),
      );

      // 1. Welcome -> Register
      await tester.tap(find.byKey(const Key('welcome_register')));
      await tester.pumpAndSettle();

      // 2. Registrasi akun
      await tester.enterText(
        find.byKey(const Key('register_name')),
        'Ahmad Fauzan',
      );
      await tester.enterText(
        find.byKey(const Key('register_nim')),
        '22A0000001',
      );
      await tester.enterText(
        find.byKey(const Key('register_email')),
        'fauzan@mail.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password')),
        'Rahasia123',
      );
      await tester.tap(find.byKey(const Key('register_submit')));
      await tester.pumpAndSettle();

      // 3. Home tampil -> Tambah Kebiasaan
      expect(find.text('Halo, Ahmad'), findsOneWidget);
      await tester.tap(find.byKey(const Key('add_habit_fab')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('habit_name')),
        'Belajar Flutter 1 Jam',
      );
      await tester.tap(find.byKey(const Key('habit_save')));
      await tester.pumpAndSettle();

      // 4. Kebiasaan tampil & centang harian
      expect(find.text('Belajar Flutter 1 Jam'), findsOneWidget);
      final habitId = habits.habits.first.id;
      await tester.tap(find.byKey(Key('habit_check_$habitId')));
      await tester.pumpAndSettle();
      expect(habits.completedTodayCount, 1);

      // 5. Logout via Drawer
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      final keluarFinder = find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Keluar'),
      );
      await tester.ensureVisible(keluarFinder);
      await tester.pumpAndSettle();
      await tester.tap(keluarFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Keluar'));
      await tester.pumpAndSettle();

      // 6. Kembali ke WelcomePage
      expect(find.byKey(const Key('welcome_register')), findsOneWidget);
    },
  );
}
