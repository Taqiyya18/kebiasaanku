import 'package:shared_preferences/shared_preferences.dart';
import '../models/quote.dart';

class SettingsStorage {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  Future<void> setDarkMode(bool value) => _prefs.setBool('dark_mode', value);

  Future<bool> getDarkMode() async {
    return await _prefs.getBool('dark_mode') ?? false;
  }

  Future<void> setLastEmail(String email) =>
      _prefs.setString('last_email', email);

  Future<String?> getLastEmail() => _prefs.getString('last_email');

  Future<void> clearLastEmail() => _prefs.remove('last_email');

  Future<void> setReminderEnabled(bool value) =>
      _prefs.setBool('reminder_enabled', value);

  Future<bool> getReminderEnabled() async {
    return await _prefs.getBool('reminder_enabled') ?? true;
  }

  Future<void> setDefaultReminderTime(String time) =>
      _prefs.setString('default_reminder_time', time);

  Future<String> getDefaultReminderTime() async {
    return await _prefs.getString('default_reminder_time') ?? '20:00';
  }

  Future<void> saveLastQuote(Quote quote) async {
    await _prefs.setString('last_quote_text', quote.quote);
    await _prefs.setString('last_quote_author', quote.author);
  }

  Future<Quote?> getLastQuote() async {
    final text = await _prefs.getString('last_quote_text');
    if (text == null || text.isEmpty) return null;
    final author = await _prefs.getString('last_quote_author') ?? 'Anonim';
    return Quote(id: 0, quote: text, author: author);
  }
}
