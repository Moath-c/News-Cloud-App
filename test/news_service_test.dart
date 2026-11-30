import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:news_app/services/news_service.dart';

void main() {
  test(
    'uses English GNews headlines and caches categories independently',
    () async {
      final calls = <String?>[];
      final service = NewsService(
        apiKey: 'test-placeholder',
        client: MockClient((request) async {
          expect(request.url.host, 'gnews.io');
          expect(request.url.path, '/api/v4/top-headlines');
          expect(request.url.queryParameters['lang'], 'en');
          expect(request.url.queryParameters['max'], '10');
          expect(request.url.queryParameters['apikey'], 'test-placeholder');
          final category = request.url.queryParameters['category'];
          calls.add(category);
          return http.Response('{"articles":[{"title":"$category"}]}', 200);
        }),
      );

      expect((await service.getNews('All')).single.title, 'general');
      expect((await service.getNews('Technology')).single.title, 'technology');
      await service.getNews('All');
      await service.getNews('Technology');
      expect(calls, ['general', 'technology']);

      await service.getNews('Technology', forceRefresh: true);
      expect(calls, ['general', 'technology', 'technology']);
    },
  );

  test(
    'combines concurrent calls and does not cache a failed response',
    () async {
      final response = Completer<http.Response>();
      var callCount = 0;
      final service = NewsService(
        apiKey: 'test-placeholder',
        client: MockClient((request) async {
          callCount++;
          if (callCount == 1) return response.future;
          return http.Response('{"articles":[]}', 200);
        }),
      );

      final first = service.getNews('Health');
      final second = service.getNews('Health', forceRefresh: true);
      final checks = Future.wait([
        expectLater(first, throwsA(isA<NewsLoadException>())),
        expectLater(second, throwsA(isA<NewsLoadException>())),
      ]);
      response.complete(http.Response('{"errors":["rate limit"]}', 429));
      await checks;
      expect(callCount, 1);
      expect(await service.getNews('Health'), isEmpty);
      expect(callCount, 2);
    },
  );

  test('expires cached categories', () async {
    var calls = 0;
    final service = NewsService(
      apiKey: 'test-placeholder',
      cacheDuration: Duration.zero,
      client: MockClient((request) async {
        calls++;
        return http.Response('{"articles":[]}', 200);
      }),
    );

    await service.getNews('Science');
    await service.getNews('Science');
    expect(calls, 2);
  });

  test('requires a key and does not make a request without one', () async {
    final service = NewsService(
      apiKey: '',
      client: MockClient(
        (request) async => throw StateError('Unexpected request'),
      ),
    );

    await expectLater(
      service.getNews('All'),
      throwsA(isA<NewsLoadException>()),
    );
  });
}
