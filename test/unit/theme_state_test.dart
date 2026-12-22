import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/state/theme_state.dart';
import '../helpers/fakes.dart';

void main() {
  test('load membaca preferensi mode gelap dan pengingat', () async {
    final storage = FakeSettingsStorage()
      ..dark = true
      ..reminderEnabled = false
      ..defaultReminderTime = '06:30';
    final theme = ThemeState(storage);

    await theme.load();

    expect(theme.isDark, isTrue);
    expect(theme.mode, ThemeMode.dark);
    expect(theme.reminderEnabled, isFalse);
    expect(theme.defaultReminderTime, '06:30');
  });

  test('setDark mengubah mode, memberi tahu listener, dan menyimpan', () {
    final storage = FakeSettingsStorage();
    final theme = ThemeState(storage);
    var notified = 0;
    theme.addListener(() => notified++);

    theme.setDark(true);

    expect(theme.isDark, isTrue);
    expect(notified, 1);
    expect(storage.dark, isTrue);
  });
}
