import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_gate.dart';
import 'firebase_options.dart';
import 'messaging/messaging_service.dart';
import 'state/account_state.dart';
import 'state/habit_state.dart';
import 'state/theme_state.dart';
import 'storage/settings_storage.dart';
import 'theme/app_theme.dart';

final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    if (kDebugMode) {
      debugPrint(
        'Firebase belum dikonfigurasi. Jalankan `flutterfire configure`: $e',
      );
    }
  }

  final account = AccountState();
  final theme = ThemeState(SettingsStorage());
  final habits = HabitState();

  await Future.wait([
    account.restoreSession().catchError((_) {}),
    theme.load(),
  ]);

  if (Firebase.apps.isNotEmpty) {
    setupMessaging(
      onForegroundMessage: (message) {
        final title = message.notification?.title ?? 'Pengingat Habit Tracker';
        final body = message.notification?.body;
        messengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text(body != null ? '$title: $body' : title),
          ),
        );
      },
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: account),
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider.value(value: habits),
      ],
      child: const KebiasaanKuApp(),
    ),
  );
}

class KebiasaanKuApp extends StatelessWidget {
  const KebiasaanKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<ThemeState, ThemeMode>((s) => s.mode);

    return MaterialApp(
      title: 'Habit Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      scaffoldMessengerKey: messengerKey,
      home: const AuthGate(),
    );
  }
}
