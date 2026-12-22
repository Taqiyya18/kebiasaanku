import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.completedToday,
    required this.currentStreak,
    required this.onToggle,
    required this.onTap,
  });

  final Habit habit;
  final bool completedToday;
  final int currentStreak;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Belajar':
        return Icons.menu_book_rounded;
      case 'Olahraga':
        return Icons.fitness_center_rounded;
      case 'Tidur':
        return Icons.bedtime_rounded;
      default:
        return Icons.check_circle_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final borderColor = completedToday
        ? (isDark ? AppColors.darkPrimary : AppColors.primaryBorder)
        : (isDark ? AppColors.darkBorder : AppColors.border);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: completedToday
                      ? (isDark
                          ? primary.withValues(alpha: 0.16)
                          : AppColors.primarySoft)
                      : (isDark ? AppColors.darkBorder : AppColors.muted),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _iconForCategory(habit.category),
                  size: 20,
                  color: completedToday
                      ? primary
                      : (isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${habit.category} • ${habit.reminderTime} • $currentStreak hari beruntun',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                key: Key('habit_check_${habit.id}'),
                borderRadius: BorderRadius.circular(999),
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: completedToday ? primary : Colors.transparent,
                    border: Border.all(
                      color: completedToday
                          ? primary
                          : (isDark ? AppColors.darkBorder : AppColors.border),
                      width: 2,
                    ),
                  ),
                  child: completedToday
                      ? Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: isDark
                              ? AppColors.darkBackground
                              : Colors.white,
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
