import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'login_page.dart';
import 'register_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  void _openRegister(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primaryBtnBg =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final primaryBtnFg =
        isDark ? AppColors.darkBackground : AppColors.surface;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: primaryBtnBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.assignment_turned_in_rounded,
                  color: primaryBtnFg,
                  size: 34,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Habit Tracker',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: primary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Bangun kebiasaan baik,\nsatu hari sekali.',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                'Lacak rutinitas belajar, olahraga, dan tidur teratur dengan streak harian, statistik mingguan, dan pengingat otomatis.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                      height: 1.5,
                    ),
              ),
              const SizedBox(height: 24),
              const _HighlightTile(
                text: 'Centang harian & hitungan streak otomatis',
              ),
              const SizedBox(height: 10),
              const _HighlightTile(
                text: 'Tetap berjalan saat offline & sinkron ke cloud',
              ),
              const SizedBox(height: 10),
              const _HighlightTile(
                text: 'Kutipan motivasi & pengingat FCM harian',
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: const Key('welcome_register'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBtnBg,
                    foregroundColor: primaryBtnFg,
                  ),
                  onPressed: () => _openRegister(context),
                  child: const Text('Mulai Sekarang'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  key: const Key('welcome_login'),
                  onPressed: () => _openLogin(context),
                  child: const Text('Masuk ke Akun'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
