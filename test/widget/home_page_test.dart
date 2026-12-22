import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/models/user.dart';
import 'package:kebiasaanku/pages/home_page.dart';
import 'package:kebiasaanku/state/account_state.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import 'package:kebiasaanku/state/theme_state.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeAuthService auth;
  late AccountState account;
  late FakeHabitService habitService;
  late HabitState habitState;

  setUp(() async {
    auth = FakeAuthService();
    final profiles = FakeProfileService();
    profiles.store['uid-fauzan@mail.com'] = const User(
      name: 'Fauzan Mustamin',
      nim: '22A0000001',
      email: 'fauzan@mail.com',
      age: 20,
      role: 'Mahasiswa',
    );
    account = makeAccount(auth: auth, profiles: profiles);
    await account.login('fauzan@mail.com', 'rahasia1');

    habitService = FakeHabitService();
    habitService.remoteHabits.add(
      const Habit(
        id: 'h1',
        name: 'Belajar Flutter 1 Jam',
        category: 'Belajar',
        targetPerWeek: 5,
        reminderTime: '19:00',
        updatedAt: '2026-12-22',
      ),
    );
    habitState = makeHabitState(habitService: habitService);
  });

  Future<void> openHome(WidgetTester tester, {ThemeState? theme}) async {
    await tester.pumpWidget(
      buildTestApp(
        home: const HomePage(),
        account: account,
        theme: theme,
        habits: habitState,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan sapaan, daftar kebiasaan, dan centang harian', (tester) async {
    await openHome(tester);

    expect(find.text('Halo, Fauzan'), findsOneWidget);
    expect(find.text('Belajar Flutter 1 Jam'), findsOneWidget);
    expect(habitState.completedTodayCount, 0);

    await tester.tap(find.byKey(const Key('habit_check_h1')));
    await tester.pumpAndSettle();

    expect(habitState.completedTodayCount, 1);
  });

  testWidgets('Drawer switch Mode Gelap dan konfirmasi logout berfungsi', (tester) async {
    final storage = FakeSettingsStorage();
    final theme = ThemeState(storage);
    await openHome(tester, theme: theme);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Home'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Pengaturan'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Riwayat Aktivitas'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Data Cloud'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Catatan Cloud'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(SwitchListTile),
      ),
    );
    await tester.pumpAndSettle();
    expect(theme.isDark, isTrue);
    expect(storage.dark, isTrue);

    final keluarFinder = find.descendant(
      of: find.byType(Drawer),
      matching: find.text('Keluar'),
    );
    await tester.ensureVisible(keluarFinder);
    await tester.pumpAndSettle();
    await tester.tap(keluarFinder);
    await tester.pumpAndSettle();
    expect(find.text('Konfirmasi Keluar'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Keluar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(auth.logoutCalls, 1);
    expect(account.isLoggedIn, isFalse);
  });
}
