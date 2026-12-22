import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/motivation_post.dart';
import '../models/quote.dart';

class QuoteApiService {
  static const _quotesBaseUrl = 'https://dummyjson.com';
  static const _postsBaseUrl = 'https://jsonplaceholder.typicode.com';

  Future<Quote> fetchRandomQuote() async {
    final response = await http
        .get(Uri.parse('$_quotesBaseUrl/quotes/random'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}: gagal mengambil kutipan');
    }

    final map = jsonDecode(response.body) as Map<String, dynamic>;
    return Quote.fromJson(map);
  }

  Future<List<Quote>> fetchQuotes({int limit = 15}) async {
    final response = await http
        .get(Uri.parse('$_quotesBaseUrl/quotes?limit=$limit'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}: gagal mengambil daftar kutipan');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final list = (decoded['quotes'] as List<dynamic>? ?? []);
    return list
        .map((item) => Quote.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Write operation (POST) to satisfy Praktikum 8 & Bab XIV REST API requirement.
  Future<MotivationPost> createReflection(String title, String body) async {
    final response = await http
        .post(
          Uri.parse('$_postsBaseUrl/posts'),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode({
            'userId': 1,
            'title': title,
            'body': body,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 201) {
      throw Exception('HTTP ${response.statusCode}: gagal mengirim refleksi');
    }

    final map = jsonDecode(response.body) as Map<String, dynamic>;
    return MotivationPost.fromJson(map);
  }
}
