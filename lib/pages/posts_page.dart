import 'package:flutter/material.dart';
import '../services/post_repository.dart';
import '../theme/app_theme.dart';
import 'create_post_page.dart';
import 'post_detail_page.dart';

class PostsPage extends StatefulWidget {
  const PostsPage({super.key, this.repository});

  final PostRepository? repository;

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  late final PostRepository _repo;
  late Future<PostsResult> _futurePosts;
  String _query = '';
  int _pending = 0;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? PostRepository();
    _futurePosts = _repo.loadPosts();
    _loadPending();
  }

  Future<void> _loadPending() async {
    try {
      final count = await _repo.pendingCount();
      if (!mounted) return;
      setState(() => _pending = count);
    } catch (_) {}
  }

  void _reload() {
    setState(() {
      _futurePosts = _repo.loadPosts();
    });
    _loadPending();
  }

  Future<void> _sync() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _syncing = true);
    try {
      final count = await _repo.syncDrafts();
      messenger.showSnackBar(
        SnackBar(content: Text('$count draf berhasil disinkronkan')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Sinkronisasi gagal: $e')),
      );
    }
    if (!mounted) return;
    setState(() => _syncing = false);
    _loadPending();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final avatarBg = isDark ? AppColors.darkBorder : AppColors.muted;
    final avatarFg =
        isDark ? AppColors.darkPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Cloud'),
        actions: [
          if (_pending > 0)
            IconButton(
              tooltip: 'Sinkronkan $_pending draf',
              onPressed: _syncing ? null : _sync,
              icon: Badge(
                label: Text('$_pending'),
                child: const Icon(Icons.cloud_upload_outlined),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primary,
        foregroundColor: isDark ? AppColors.darkBackground : AppColors.surface,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Buat Post',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreatePostPage(repository: _repo),
            ),
          );
          _loadPending();
        },
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Cari berdasarkan judul',
              ),
              onChanged: (value) {
                setState(() => _query = value.trim().toLowerCase());
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<PostsResult>(
              future: _futurePosts,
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
                          Text(
                            'Error: ${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          FilledButton(
                            onPressed: _reload,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final result = snapshot.data;
                final all = result?.posts ?? [];
                if (all.isEmpty) {
                  return const Center(child: Text('Data kosong'));
                }

                final posts = all
                    .where((p) => p.title.toLowerCase().contains(_query))
                    .toList();

                return Column(
                  children: [
                    if (result != null && result.fromCache)
                      MaterialBanner(
                        leading: const Icon(Icons.cloud_off_rounded),
                        content: const Text(
                          'Mode offline: menampilkan data tersimpan',
                        ),
                        actions: [
                          TextButton(
                            onPressed: _reload,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    Expanded(
                      child: posts.isEmpty
                          ? Center(
                              child: Text('Tidak ada hasil untuk "$_query"'),
                            )
                          : RefreshIndicator(
                              onRefresh: () async {
                                _reload();
                                try {
                                  await _futurePosts;
                                } catch (_) {}
                              },
                              child: ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  4,
                                  16,
                                  88,
                                ),
                                itemCount: posts.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final post = posts[index];
                                  return Card(
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      leading: CircleAvatar(
                                        radius: 20,
                                        backgroundColor: avatarBg,
                                        child: Text(
                                          '${post.id}',
                                          style: TextStyle(
                                            color: avatarFg,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        post.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          height: 1.25,
                                        ),
                                      ),
                                      subtitle: Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text(
                                          post.body,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13,
                                            height: 1.35,
                                            color: secondaryText,
                                          ),
                                        ),
                                      ),
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              PostDetailPage(post: post),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
