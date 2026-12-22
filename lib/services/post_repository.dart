import '../models/draft.dart';
import '../models/post.dart';
import '../storage/database_helper.dart';
import 'api_service.dart';

class PostsResult {
  final List<Post> posts;
  final bool fromCache;

  const PostsResult({required this.posts, required this.fromCache});
}

class PostRepository {
  PostRepository({ApiService? api, DatabaseHelper? db})
      : _api = api ?? ApiService(),
        _db = db ?? DatabaseHelper.instance;

  final ApiService _api;
  final DatabaseHelper _db;

  Future<PostsResult> loadPosts() async {
    try {
      final posts = await _api.fetchPosts();
      await _db.replaceCachedPosts(posts);
      return PostsResult(posts: posts, fromCache: false);
    } catch (e) {
      final cached = await _db.getCachedPosts();
      if (cached.isEmpty) rethrow;
      return PostsResult(posts: cached, fromCache: true);
    }
  }

  Future<Post?> submitOrSaveDraft(String title, String body) async {
    try {
      return await _api.createPost(title, body);
    } catch (_) {
      await _db.insertDraft(
        Draft(
          title: title,
          body: body,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
      return null;
    }
  }

  Future<int> pendingCount() => _db.countPendingDrafts();

  Future<int> syncDrafts() async {
    final drafts = await _db.getPendingDrafts();
    var count = 0;
    for (final draft in drafts) {
      await _api.createPost(draft.title, draft.body);
      await _db.markDraftSynced(draft.id!);
      count++;
    }
    return count;
  }
}
