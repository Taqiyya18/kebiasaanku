import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/pages/habit_form_page.dart';
import 'package:kebiasaanku/state/account_state.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import '../helpers/fakes.dart';

void main() {
  late AccountState account;
  late HabitState habitState;

  setUp(() async {
    account = makeAccount();
    await account.login('fauzan@mail.com', 'rahasia1');
    habitState = makeHabitState();
  });

  Future<void> openForm(WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestApp(
        home: launcher(const HabitFormPage()),
        account: account,
        habits: habitState,
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('form kosong menolak simpan', (tester) async {
    await openForm(tester);

    await tester.tap(find.byKey(const Key('habit_save')));
    await tester.pumpAndSettle();

    expect(find.text('Nama kebiasaan wajib diisi'), findsOneWidget);
    expect(habitState.habits, isEmpty);
  });

  testWidgets('menyimpan kebiasaan baru ke HabitState', (tester) async {
    await openForm(tester);

    await tester.enterText(
      find.byKey(const Key('habit_name')),
      'Olahraga Pagi 30 Menit',
    );
    await tester.tap(find.text('Olahraga'));
    await tester.tap(find.byKey(const Key('habit_save')));
    await tester.pumpAndSettle();

    expect(habitState.habits.length, 1);
    expect(habitState.habits.first.name, 'Olahraga Pagi 30 Menit');
    expect(habitState.habits.first.category, 'Olahraga');
    expect(find.byType(HabitFormPage), findsNothing);
  });
}
