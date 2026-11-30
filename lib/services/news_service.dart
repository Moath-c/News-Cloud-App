import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/article_model.dart';

class NewsLoadException implements Exception {
  const NewsLoadException(this.message);

  final String message;
}

class NewsService {
  static const _configuredKey = String.fromEnvironment('GNEWS_API_KEY');

  NewsService({
    http.Client? client,
    String apiKey = _configuredKey,
    Duration cacheDuration = const Duration(minutes: 10),
  }) : _get = client == null ? http.get : client.get,
       _apiKey = apiKey,
       _cacheDuration = cacheDuration;

  final Future<http.Response> Function(Uri) _get;
  final String _apiKey;
  final Duration _cacheDuration;

  final _cache =
      <String, ({List<ArticleModel> articles, DateTime expiresAt})>{};
  final _pending = <String, Future<List<ArticleModel>>>{};

  Future<List<ArticleModel>> getNews(
    String category, {
    bool forceRefresh = false,
  }) async {
    final apiCategory = category == 'All' ? 'general' : category.toLowerCase();
    final pending = _pending[apiCategory];
    if (pending != null) return pending;

    final cached = _cache[apiCategory];
    if (!forceRefresh &&
        cached != null &&
        DateTime.now().isBefore(cached.expiresAt)) {
      return cached.articles;
    }

    final request = _fetchNews(category, apiCategory);
    _pending[apiCategory] = request;
    try {
      final articles = await request;
      _cache[apiCategory] = (
        articles: articles,
        expiresAt: DateTime.now().add(_cacheDuration),
      );
      return articles;
    } finally {
      _pending.remove(apiCategory);
    }
  }

  Future<List<ArticleModel>> _fetchNews(
    String category,
    String apiCategory,
  ) async {
    if (_apiKey.trim().isEmpty) {
      throw const NewsLoadException(
        'Start NewsCloud with a GNews API key. See the README for setup.',
      );
    }

    final url = Uri.https('gnews.io', '/api/v4/top-headlines', {
      'category': apiCategory,
      'lang': 'en',
      'max': '10',
      'nullable': 'description,content,image',
      'apikey': _apiKey,
    });

    final http.Response response;
    try {
      response = await _get(url).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const NewsLoadException('The request timed out. Please try again.');
    } on http.ClientException {
      throw const NewsLoadException('Check your connection and try again.');
    }

    if (response.statusCode != 200) {
      throw NewsLoadException(switch (response.statusCode) {
        401 || 403 =>
          'Check your GNews API key and request allowance, then try again.',
        429 => 'GNews is limiting requests. Try again later.',
        _ => 'GNews could not load headlines. Please try again.',
      });
    }

    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final articles = data is Map<String, dynamic> ? data['articles'] : null;
      if (articles is! List) throw const FormatException();
      return List.unmodifiable(
        articles.whereType<Map<String, dynamic>>().map(
          (json) => ArticleModel.fromJson(json, category),
        ),
      );
    } on FormatException {
      throw const NewsLoadException('GNews returned an unexpected response.');
    }
  }
}
