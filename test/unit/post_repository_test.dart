import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/post.dart';
import 'package:kebiasaanku/services/post_repository.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeApiService api;
  late FakeDatabaseHelper db;
  late PostRepository repo;

  const posts = [
    Post(userId: 1, id: 1, title: 'sunt aut facere', body: 'quia et suscipit'),
    Post(userId: 1, id: 2, title: 'qui est esse', body: 'est rerum tempore'),
  ];

  setUp(() {
    api = FakeApiService();
    db = FakeDatabaseHelper();
    repo = PostRepository(api: api, db: db);
  });

  group('PostRepository (Data Cloud)', () {
    test('online: mengembalikan data server dan memperbarui cache', () async {
      api.posts = posts;
      final result = await repo.loadPosts();
      expect(result.fromCache, isFalse);
      expect(result.posts.length, 2);
      expect(db.postsCache.length, 2);
    });

    test('offline dengan cache: mengembalikan data cache', () async {
      db.postsCache = [posts.first];
      api.fail = true;
      final result = await repo.loadPosts();
      expect(result.fromCache, isTrue);
      expect(result.posts.single.id, 1);
    });

    test('offline tanpa cache: error diteruskan', () async {
      api.fail = true;
      await expectLater(repo.loadPosts(), throwsException);
    });

    test('submitOrSaveDraft offline menyimpan draf lalu syncDrafts mengirim', () async {
      api.fail = true;
      final created = await repo.submitOrSaveDraft('Judul', 'Isi post lengkap');
      expect(created, isNull);
      expect(await repo.pendingCount(), 1);

      api.fail = false;
      final count = await repo.syncDrafts();
      expect(count, 1);
      expect(await repo.pendingCount(), 0);
      expect(api.created.length, 1);
    });
  });
}
