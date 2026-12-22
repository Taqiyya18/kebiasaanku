import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../services/streak_calculator.dart';
import '../state/account_state.dart';
import '../state/habit_state.dart';
import '../theme/app_theme.dart';
import 'habit_form_page.dart';

/// Displays detailed streak & 28-day history for a Habit passed via constructor.
class HabitDetailPage extends StatelessWidget {
  const HabitDetailPage({
    super.key,
    required this.habit,
  });

  final Habit habit;

  Future<void> _confirmDelete(BuildContext context, Habit currentHabit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kebiasaan'),
        content: Text(
          'Hapus "${currentHabit.name}" beserta riwayat centangnya?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final account = context.read<AccountState>();
    final uid = account.currentUid ?? 'local-user';
    await context.read<HabitState>().deleteHabit(uid, currentHabit.id);
    account.recordActivity('Menghapus kebiasaan "${currentHabit.name}"');
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    final habitState = context.watch<HabitState>();
    final currentHabit = habitState.habits.firstWhere(
      (h) => h.id == habit.id,
      orElse: () => habit,
    );
    final currentStreak = habitState.currentStreakFor(currentHabit.id);
    final longestStreak = habitState.longestStreakFor(currentHabit.id);
    final weeklyDone = habitState.weeklyCompletedFor(currentHabit.id);
    final weeklyRatio = currentHabit.targetPerWeek > 0
        ? (weeklyDone / currentHabit.targetPerWeek).clamp(0.0, 1.0)
        : 0.0;

    final now = DateTime.now();
    final last28Days = List.generate(
      28,
      (i) => now.subtract(Duration(days: 27 - i)),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kebiasaan'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HabitFormPage(habit: currentHabit),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
            onPressed: () => _confirmDelete(context, currentHabit),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? primary.withValues(alpha: 0.16)
                          : AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      currentHabit.category,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    currentHabit.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Target ${currentHabit.targetPerWeek}x / minggu  •  Pengingat ${currentHabit.reminderTime} WIB',
                    style: TextStyle(color: secondaryText, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurface
                        : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkPrimary
                          : AppColors.primaryBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Streak Saat Ini',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$currentStreak Hari',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        habitState.isCompletedToday(currentHabit.id)
                            ? 'Aktif hari ini'
                            : 'Belum dicentang hari ini',
                        style: TextStyle(fontSize: 11, color: secondaryText),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Streak Terpanjang',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: secondaryText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$longestStreak Hari',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Rekor pribadi',
                          style: TextStyle(fontSize: 11, color: secondaryText),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Target Minggu Ini',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '$weeklyDone / ${currentHabit.targetPerWeek} hari (${(weeklyRatio * 100).round()}%)',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: primary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: weeklyRatio,
                      minHeight: 8,
                      backgroundColor:
                          isDark ? AppColors.darkBorder : AppColors.muted,
                      color: primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Riwayat 28 Hari Terakhir',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ketuk kotak tanggal untuk mengubah status centang.',
                    style: TextStyle(fontSize: 12, color: secondaryText),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemCount: last28Days.length,
                    itemBuilder: (context, index) {
                      final date = last28Days[index];
                      final key = StreakCalculator.formatDate(date);
                      final done = habitState.isCompletedOn(
                        currentHabit.id,
                        key,
                      );
                      final isToday = index == last28Days.length - 1;

                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          final uid = context.read<AccountState>().currentUid ??
                              'local-user';
                          context.read<HabitState>().toggleCheckIn(
                                uid,
                                currentHabit.id,
                                dateKey: key,
                              );
                        },
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: done
                                ? primary
                                : (isDark
                                    ? AppColors.darkBorder
                                    : AppColors.muted),
                            borderRadius: BorderRadius.circular(10),
                            border: isToday
                                ? Border.all(
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.textPrimary,
                                    width: 1.8,
                                  )
                                : null,
                          ),
                          child: Text(
                            '${date.day}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: done
                                  ? (isDark
                                      ? AppColors.darkBackground
                                      : Colors.white)
                                  : secondaryText,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
