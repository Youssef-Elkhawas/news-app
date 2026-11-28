import 'dart:async';
import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:news_app/models/news_model.dart';

class NewsApiException implements Exception {
  NewsApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class FetchNewsService {
  Future<List<NewsModel>> newsList({required String category}) async {
    final apiKey = dotenv.env['NEWS_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw NewsApiException("NEWS_API_KEY is missing from the .env file");
    }

    final uri = Uri.https('newsapi.org', '/v2/everything', {
      'q': category,
      'sortBy': 'publishedAt',
      'apiKey': apiKey,
    });

    final response = await _get(uri);

    if (response.statusCode != 200) {
      throw NewsApiException(_errorMessage(response.statusCode));
    }

    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final articles = (data['articles'] as List<dynamic>?) ?? const [];

      return articles
          .whereType<Map<String, dynamic>>()
          .map((item) => NewsModel.fromJson(item))
          .toList();
    } catch (_) {
      throw NewsApiException("Unexpected server response. Please try again.");
    }
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await http.get(uri).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw NewsApiException("The connection timed out. Please try again.");
    } on Exception {
      throw NewsApiException("No internet connection. Check your network.");
    }
  }

  String _errorMessage(int statusCode) {
    switch (statusCode) {
      case 401:
        return "Invalid NewsAPI key (401)";
      case 429:
        return "Request limit reached (429)";
      default:
        return "Server error $statusCode";
    }
  }
}
