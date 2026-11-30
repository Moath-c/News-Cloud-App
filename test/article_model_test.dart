import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/models/article_model.dart';

void main() {
  test('parses GNews article metadata and maps All to General', () {
    final article = ArticleModel.fromJson({
      'title': ' A headline ',
      'description': 'Article summary',
      'source': {'name': 'City Desk'},
      'image': 'https://example.com/photo.png',
      'url': 'https://example.com/story',
      'publishedAt': '2026-04-12T14:30:00Z',
    }, 'All');

    expect(article.title, 'A headline');
    expect(article.description, 'Article summary');
    expect(article.source, 'City Desk');
    expect(article.category, 'General');
    expect(article.imageUri, Uri.parse('https://example.com/photo.png'));
    expect(article.originalUri, Uri.parse('https://example.com/story'));
    expect(article.publishedAt, DateTime.utc(2026, 4, 12, 14, 30));
  });

  test('handles missing and malformed fields', () {
    final article = ArticleModel.fromJson({
      'title': ' ',
      'description': null,
      'source': 'Legacy publisher',
      'image': 'images/local.png',
      'url': 'javascript:alert(1)',
      'publishedAt': 'not a date',
    }, 'Health');

    expect(article.title, 'Untitled');
    expect(article.description, isEmpty);
    expect(article.source, 'Unknown source');
    expect(article.category, 'Health');
    expect(article.imageUri, isNull);
    expect(article.originalUri, isNull);
    expect(article.publishedAt, isNull);
  });
}
