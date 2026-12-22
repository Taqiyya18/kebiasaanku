import 'package:flutter/material.dart';
import '../models/quote.dart';
import '../services/habit_repository.dart';
import '../theme/app_theme.dart';
import 'create_motivation_page.dart';

class QuotesPage extends StatefulWidget {
  const QuotesPage({
    super.key,
    this.repository,
  });

  final HabitRepository? repository;

  @override
  State<QuotesPage> createState() => _QuotesPageState();
}

class _QuotesPageState extends State<QuotesPage> {
  late final HabitRepository _repo;
  late Future<List<Quote>> _futureQuotes;
  String _query = '';
  int _pendingDrafts = 0;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? HabitRepository();
    _futureQuotes = _repo.fetchQuotesList();
    _loadPendingDrafts();
  }

  Future<void> _loadPendingDrafts() async {
    try {
      final count = await _repo.pendingDraftCount();
      if (!mounted) return;
      setState(() => _pendingDrafts = count);
    } catch (_) {}
  }

  void _reload() {
    setState(() {
      _futureQuotes = _repo.fetchQuotesList();
    });
    _loadPendingDrafts();
  }

  Future<void> _syncDrafts() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _syncing = true);
    try {
      final count = await _repo.syncPendingDrafts();
      messenger.showSnackBar(
        SnackBar(content: Text('$count draf refleksi berhasil disinkronkan')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Sinkronisasi gagal: $e')),
      );
    }
    if (!mounted) return;
    setState(() => _syncing = false);
    _loadPendingDrafts();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Cari kutipan atau penulis...',
                  ),
                  onChanged: (value) {
                    setState(() => _query = value.trim().toLowerCase());
                  },
                ),
              ),
              const SizedBox(width: 8),
              if (_pendingDrafts > 0) ...[
                IconButton.filledTonal(
                  tooltip: 'Sinkronkan $_pendingDrafts draf',
                  onPressed: _syncing ? null : _syncDrafts,
                  icon: Badge(
                    label: Text('$_pendingDrafts'),
                    child: const Icon(Icons.cloud_upload_outlined),
                  ),
                ),
                const SizedBox(width: 4),
              ],
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor:
                      isDark ? AppColors.darkBackground : Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CreateMotivationPage(repository: _repo),
                    ),
                  );
                  _loadPendingDrafts();
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Kirim'),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Quote>>(
            future: _futureQuotes,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off_rounded, size: 42),
                        const SizedBox(height: 12),
                        Text(
                          'Gagal memuat kutipan: ${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _reload,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final all = snapshot.data ?? [];
              if (all.isEmpty) {
                return const Center(child: Text('Data kosong'));
              }

              final filtered = all.where((q) {
                if (_query.isEmpty) return true;
                return q.quote.toLowerCase().contains(_query) ||
                    q.author.toLowerCase().contains(_query);
              }).toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Text('Tidak ada hasil untuk "$_query"'),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  _reload();
                  try {
                    await _futureQuotes;
                  } catch (_) {}
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '“${item.quote}”',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    height: 1.45,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '— ${item.author}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: secondaryText,
                                  ),
                                ),
                                Text(
                                  'dummyjson.com',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
