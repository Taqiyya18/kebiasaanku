import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/account_state.dart';
import '../state/habit_state.dart';
import '../state/theme_state.dart';
import '../storage/database_helper.dart';
import '../storage/settings_storage.dart';
import '../theme/app_theme.dart';
import 'edit_profile_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    this.embedded = false,
  });

  final bool embedded;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _db = DatabaseHelper.instance;
  final _storage = SettingsStorage();

  int _cachedHabits = 0;
  int _cachedPosts = 0;
  int _pendingLogs = 0;
  int _pendingDrafts = 0;
  int _pendingPostDrafts = 0;
  String? _savedEmail;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final habits = await _db.countCachedHabits();
      final posts = await _db.countCachedPosts();
      final logs = await _db.countPendingLogs();
      final drafts = await _db.countPendingDraftPosts();
      final postDrafts = await _db.countPendingDrafts();
      final email = await _storage.getLastEmail();
      if (!mounted) return;
      setState(() {
        _cachedHabits = habits;
        _cachedPosts = posts;
        _pendingLogs = logs;
        _pendingDrafts = drafts;
        _pendingPostDrafts = postDrafts;
        _savedEmail = email;
      });
    } catch (_) {}
  }

  Future<void> _clearCache() async {
    await _db.clearCachedHabits();
    await _db.clearCachedPosts();
    await _loadStats();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cache lokal berhasil dihapus')),
    );
  }

  Future<void> _forgetEmail() async {
    await _storage.clearLastEmail();
    await _loadStats();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email tersimpan dihapus')),
    );
  }

  Future<void> _pickDefaultTime(ThemeState theme) async {
    final parts = theme.defaultReminderTime.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts.first) ?? 20,
        minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
      ),
    );
    if (picked == null) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    theme.setDefaultReminderTime('$hh:$mm');
  }

  Future<void> _confirmLogout() async {
    final account = context.read<AccountState>();
    final habitState = context.read<HabitState>();
    final navigator = Navigator.of(context);
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (shouldLogout == true) {
      habitState.clear();
      await account.logout();
      navigator.popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AccountState>().currentUser;
    final initial =
        (user?.name.isNotEmpty ?? false) ? user!.name[0].toUpperCase() : '?';

    final body = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (user != null) ...[
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              leading: CircleAvatar(
                backgroundColor: AppColors.textPrimary,
                foregroundColor: Colors.white,
                child: Text(initial),
              ),
              title: Text(
                user.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${user.nim} • ${user.email}'),
              trailing: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EditProfilePage(),
                    ),
                  );
                },
                child: const Text('Edit'),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        Card(
          child: Column(
            children: [
              Consumer<ThemeState>(
                builder: (context, theme, child) => SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Mode Gelap'),
                  subtitle: const Text('Tersimpan di shared_preferences'),
                  value: theme.isDark,
                  onChanged: (value) =>
                      context.read<ThemeState>().setDark(value),
                ),
              ),
              const Divider(height: 1),
              Consumer<ThemeState>(
                builder: (context, theme, child) => SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Pengingat Harian (FCM)'),
                  subtitle: Text('Default pukul ${theme.defaultReminderTime} WIB'),
                  value: theme.reminderEnabled,
                  onChanged: (value) =>
                      context.read<ThemeState>().setReminderEnabled(value),
                ),
              ),
              const Divider(height: 1),
              Consumer<ThemeState>(
                builder: (context, theme, child) => ListTile(
                  leading: const Icon(Icons.schedule_rounded),
                  title: const Text('Jam Pengingat Default'),
                  subtitle: Text('${theme.defaultReminderTime} WIB'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickDefaultTime(theme),
                ),
              ),
            ],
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
                  'Penyimpanan Lokal (SQLite & Preferensi)',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Text('• Cache Kebiasaan: $_cachedHabits item tersimpan'),
                const SizedBox(height: 4),
                Text('• Cache Data Cloud: $_cachedPosts post tersimpan'),
                const SizedBox(height: 4),
                Text('• Centang Menunggu Sinkronisasi: $_pendingLogs log'),
                const SizedBox(height: 4),
                Text(
                  '• Draf Menunggu Sinkronisasi: ${_pendingDrafts + _pendingPostDrafts} draf',
                ),
                const SizedBox(height: 4),
                Text('• Email Terakhir: ${_savedEmail ?? 'Belum tersimpan'}'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _clearCache,
                        child: const Text('Hapus Cache'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _forgetEmail,
                        child: const Text('Lupakan Email'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: _confirmLogout,
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Keluar dari Akun'),
        ),
      ],
    );

    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: body,
    );
  }
}
