import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../state/account_state.dart';
import '../state/habit_state.dart';
import '../state/theme_state.dart';
import '../theme/app_theme.dart';

class HabitFormPage extends StatefulWidget {
  const HabitFormPage({
    super.key,
    this.habit,
  });

  final Habit? habit;

  @override
  State<HabitFormPage> createState() => _HabitFormPageState();
}

class _HabitFormPageState extends State<HabitFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _category;
  late int _targetPerWeek;
  late String _reminderTime;

  @override
  void initState() {
    super.initState();
    final existing = widget.habit;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _category = existing?.category ?? Habit.categories.first;
    _targetPerWeek = existing?.targetPerWeek ?? 5;
    _reminderTime = existing?.reminderTime ??
        context.read<ThemeState>().defaultReminderTime;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final parts = _reminderTime.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 20,
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    setState(() => _reminderTime = '$hh:$mm');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final account = context.read<AccountState>();
    final habitState = context.read<HabitState>();
    final uid = account.currentUid ?? 'local-user';

    final nowIso = DateTime.now().toIso8601String();
    final habit = Habit(
      id: widget.habit?.id ?? 'h_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      category: _category,
      targetPerWeek: _targetPerWeek,
      reminderTime: _reminderTime,
      updatedAt: nowIso,
    );

    await habitState.saveHabit(uid, habit);
    account.recordActivity(
      widget.habit == null
          ? 'Menambah kebiasaan "${habit.name}"'
          : 'Memperbarui kebiasaan "${habit.name}"',
    );

    if (!mounted) return;
    Navigator.pop(context, habit);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final selectedBg =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final selectedFg = isDark ? AppColors.darkBackground : Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.habit == null ? 'Kebiasaan Baru' : 'Edit Kebiasaan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nama Kebiasaan',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('habit_name'),
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Belajar Flutter 1 Jam',
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Nama kebiasaan wajib diisi';
                  if (text.length > 80) return 'Maksimal 80 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Kategori',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: Habit.categories.map((cat) {
                  final selected = _category == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    selectedColor: primary,
                    labelStyle: TextStyle(
                      color: selected
                          ? (isDark ? AppColors.darkBackground : Colors.white)
                          : null,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _category = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text(
                'Target per Minggu (Hari)',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(7, (index) {
                  final day = index + 1;
                  final selected = _targetPerWeek == day;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: day < 7 ? 6 : 0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setState(() => _targetPerWeek = day),
                        child: Container(
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? selectedBg
                                : (isDark
                                    ? AppColors.darkSurface
                                    : AppColors.surface),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? selectedBg
                                  : (isDark
                                      ? AppColors.darkBorder
                                      : AppColors.border),
                            ),
                          ),
                          child: Text(
                            '$day',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: selected ? selectedFg : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              Text(
                'Jam Pengingat (FCM)',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  title: Text(
                    '$_reminderTime WIB',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: Icon(Icons.access_time_rounded, color: primary),
                  onTap: _pickTime,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: const Key('habit_save'),
                  onPressed: _save,
                  child: const Text('Simpan Kebiasaan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
