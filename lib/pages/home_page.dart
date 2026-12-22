import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../state/account_state.dart';
import '../state/habit_state.dart';
import '../state/theme_state.dart';
import '../theme/app_theme.dart';
import '../widgets/aesthetic_clock_card.dart';
import '../widgets/habit_card.dart';
import '../widgets/quote_banner_card.dart';
import 'edit_profile_page.dart';
import 'habit_detail_page.dart';
import 'habit_form_page.dart';
import 'history_page.dart';
import 'notes_page.dart';
import 'posts_page.dart';
import 'quotes_page.dart';
import 'settings_page.dart';
import 'stats_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedTab = 0;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final uid = context.read<AccountState>().currentUid;
      if (uid != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          context.read<HabitState>().loadAll(uid);
        });
      }
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final account = context.read<AccountState>();
    final habitState = context.read<HabitState>();
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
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
        );
      },
    );

    if (shouldLogout == true) {
      habitState.clear();
      await account.logout();
    }
  }

  Future<void> _syncPending(BuildContext context) async {
    final account = context.read<AccountState>();
    final habitState = context.read<HabitState>();
    final messenger = ScaffoldMessenger.of(context);
    final uid = account.currentUid;
    if (uid == null) return;

    try {
      final count = await habitState.syncPending(uid);
      account.recordActivity('Sinkronisasi $count catatan kebiasaan');
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('$count catatan berhasil disinkronkan')),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Sinkronisasi gagal: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AccountState, User?>((s) => s.currentUser);
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final titles = [
      'Halo, ${user.name.split(' ').first}',
      'Statistik Mingguan',
      'Inspirasi & Motivasi',
      'Pengaturan',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedTab]),
        actions: [
          Selector<HabitState, int>(
            selector: (_, h) => h.pendingSyncCount,
            builder: (context, pending, _) {
              if (pending == 0) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'Sinkronkan $pending catatan offline',
                onPressed: () => _syncPending(context),
                icon: Badge(
                  label: Text('$pending'),
                  child: const Icon(Icons.cloud_upload_outlined),
                ),
              );
            },
          ),
          Selector<AccountState, int>(
            selector: (context, s) => s.activities.length,
            builder: (context, count, child) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ActionChip(
                avatar: const Icon(Icons.history_rounded, size: 16),
                label: Text('$count'),
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HistoryPage(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBackground : AppColors.primary,
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor:
                    isDark ? AppColors.darkPrimary : AppColors.background,
                foregroundColor:
                    isDark ? AppColors.darkBackground : AppColors.textPrimary,
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
              ),
              accountName: Text(
                user.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppColors.surface,
                ),
              ),
              accountEmail: Text(
                '${user.nim} | ${user.email}',
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppColors.backgroundSoft,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text(
                'Edit Profil',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditProfilePage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.history_rounded),
              title: const Text(
                'Riwayat Aktivitas',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HistoryPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.cloud_outlined),
              title: const Text(
                'Data Cloud',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PostsPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.sticky_note_2_outlined),
              title: const Text(
                'Catatan Cloud',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotesPage(),
                  ),
                );
              },
            ),
            const Divider(),
            Consumer<ThemeState>(
              builder: (context, theme, child) => SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text(
                  'Mode Gelap',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                value: theme.isDark,
                onChanged: (value) =>
                    context.read<ThemeState>().setDark(value),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text(
                'Keluar',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.pop(context);
                _confirmLogout(context);
              },
            ),
          ],
        ),
      ),
      body: switch (_selectedTab) {
        0 => const _DashboardTab(),
        1 => const StatsPage(),
        2 => const QuotesPage(),
        _ => const SettingsPage(embedded: true),
      },
      floatingActionButton: _selectedTab == 0
          ? FloatingActionButton.extended(
              key: const Key('add_habit_fab'),
              backgroundColor: primary,
              foregroundColor:
                  isDark ? AppColors.darkBackground : Colors.white,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HabitFormPage(),
                  ),
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Kebiasaan'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (idx) => setState(() => _selectedTab = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Statistik',
          ),
          NavigationDestination(
            icon: Icon(Icons.format_quote_outlined),
            selectedIcon: Icon(Icons.format_quote_rounded),
            label: 'Motivasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Consumer<HabitState>(
      builder: (context, habitState, child) {
        final pct = (habitState.todayProgress * 100).round();

        return RefreshIndicator(
          onRefresh: () async {
            final uid = context.read<AccountState>().currentUid;
            if (uid != null) {
              await context.read<HabitState>().loadAll(uid);
            }
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            children: [
              if (habitState.isOffline) ...[
                MaterialBanner(
                  leading: const Icon(Icons.cloud_off_rounded),
                  content: const Text(
                    'Mode offline: menampilkan data tersimpan di perangkat',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        final uid = context.read<AccountState>().currentUid;
                        if (uid != null) {
                          context.read<HabitState>().loadAll(uid);
                        }
                      },
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              const AestheticClockCard(),
              const SizedBox(height: 14),
              QuoteBannerCard(
                quote: habitState.dailyQuote,
                onRefresh: () =>
                    context.read<HabitState>().refreshDailyQuote(),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.textPrimary,
                  borderRadius: BorderRadius.circular(16),
                  border: isDark
                      ? Border.all(color: AppColors.darkBorder)
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Progres Hari Ini',
                          style: TextStyle(
                            color: AppColors.darkTextSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '$pct%',
                          style: const TextStyle(
                            color: AppColors.darkPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: habitState.todayProgress,
                        minHeight: 8,
                        backgroundColor: AppColors.darkBorder,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${habitState.completedTodayCount} dari ${habitState.habits.length} kebiasaan selesai',
                          style: const TextStyle(
                            color: AppColors.darkTextPrimary,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Streak terbaik: ${habitState.bestActiveStreak()} hari',
                          style: const TextStyle(
                            color: AppColors.darkPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Kebiasaan Hari Ini',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HabitFormPage(),
                        ),
                      );
                    },
                    child: Text(
                      '+ Tambah',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (habitState.isLoading && habitState.habits.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (habitState.habits.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.checklist_rounded,
                          size: 40,
                          color: secondaryText,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Belum ada kebiasaan',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tambahkan kebiasaan belajar, olahraga, atau tidur teratur untuk memulai streak.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: secondaryText, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...habitState.habits.map((habit) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: HabitCard(
                      habit: habit,
                      completedToday: habitState.isCompletedToday(habit.id),
                      currentStreak: habitState.currentStreakFor(habit.id),
                      onToggle: () async {
                        final account = context.read<AccountState>();
                        final uid = account.currentUid ?? 'local-user';
                        await context
                            .read<HabitState>()
                            .toggleCheckIn(uid, habit.id);
                        account.recordActivity(
                          'Centang harian "${habit.name}"',
                        );
                      },
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => HabitDetailPage(habit: habit),
                          ),
                        );
                      },
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
