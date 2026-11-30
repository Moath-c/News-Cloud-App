import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:news_app/main.dart';

import 'package:news_app/services/news_service.dart';

http.Response _headlines(
  String title, {
  String? image,
  String? url = 'https://example.com/story',
}) {
  return http.Response(
    jsonEncode({
      'articles': [
        {
          'title': title,
          'description': 'A summary for this headline.',
          'source': {'name': 'City Desk'},
          'publishedAt': '2026-04-12T12:00:00Z',
          'image': image,
          'url': url,
        },
      ],
    }),
    200,
  );
}

Future<void> _showApp(
  WidgetTester tester,
  Future<http.Response> Function(http.Request) handler,
) async {
  final client = MockClient(handler);
  addTearDown(client.close);
  await tester.pumpWidget(
    MyApp(
      newsService: NewsService(client: client, apiKey: 'test-placeholder'),
    ),
  );
}

void main() {
  testWidgets('switches categories and ignores a stale response', (
    tester,
  ) async {
    final general = Completer<http.Response>();
    await _showApp(tester, (request) async {
      return request.url.queryParameters['category'] == 'general'
          ? general.future
          : _headlines('Technology headline');
    });

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Technology'));
    await tester.pumpAndSettle();
    expect(find.text('Technology news'), findsOneWidget);
    expect(find.text('Technology headline'), findsOneWidget);
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Technology'),
    );
    expect(chip.selected, isTrue);

    general.complete(_headlines('General headline'));
    await tester.pumpAndSettle();
    expect(find.text('Technology headline'), findsOneWidget);
    expect(find.text('General headline'), findsNothing);
  });

  testWidgets('retries errors and supports pull-to-refresh on an empty feed', (
    tester,
  ) async {
    var requests = 0;
    await _showApp(tester, (request) async {
      return switch (++requests) {
        1 => http.Response('{}', 503),
        2 => http.Response('{"articles":[]}', 200),
        _ => _headlines('Refreshed headline'),
      };
    });
    await tester.pumpAndSettle();

    expect(find.text('Unable to load headlines'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('No headlines yet'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 340));
    await tester.pumpAndSettle();
    expect(requests, 3);
    expect(find.text('Refreshed headline'), findsOneWidget);
  });

  testWidgets('keeps current headlines when refresh fails', (tester) async {
    var requests = 0;
    await _showApp(tester, (request) async {
      return ++requests == 1
          ? _headlines('Cached headline')
          : http.Response('{}', 429);
    });
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Refresh news'));
    await tester.pumpAndSettle();
    expect(find.text('Cached headline'), findsOneWidget);
    expect(find.textContaining('Refresh failed.'), findsOneWidget);
  });

  testWidgets('shows metadata, missing image fallback, and article details', (
    tester,
  ) async {
    await _showApp(tester, (request) async => _headlines('A headline'));
    await tester.pumpAndSettle();

    expect(find.text('City Desk'), findsOneWidget);
    expect(find.textContaining('2026'), findsOneWidget);
    expect(find.byIcon(Icons.newspaper_rounded), findsOneWidget);
    await tester.ensureVisible(find.text('A headline'));
    await tester.tap(find.text('A headline'));
    await tester.pumpAndSettle();

    expect(find.text('Article'), findsOneWidget);
    expect(find.text('A summary for this headline.'), findsOneWidget);
    expect(find.text('Open original article'), findsOneWidget);
    expect(find.text('City Desk'), findsOneWidget);
  });

  testWidgets('shows a fallback for a broken image and omits invalid links', (
    tester,
  ) async {
    await _showApp(tester, (request) async {
      return _headlines(
        'A headline',
        image: 'https://example.com/broken.png',
        url: 'javascript:alert(1)',
      );
    });
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.newspaper_rounded), findsOneWidget);

    await tester.ensureVisible(find.text('A headline'));
    await tester.tap(find.text('A headline'));
    await tester.pumpAndSettle();
    expect(find.text('Original article link unavailable.'), findsOneWidget);
    expect(find.text('Open original article'), findsNothing);
  });

  testWidgets('adapts to a narrow viewport and switches to dark mode', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _showApp(tester, (request) async => _headlines('A headline'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<ThemeMode>, 'Dark'),
    );
    await tester.pumpAndSettle();

    final title = tester.element(find.text('A headline'));
    expect(Theme.of(title).brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lays out multiple headlines side by side on desktop', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _showApp(
      tester,
      (request) async => http.Response(
        '{"articles":[{"title":"Lead"},{"title":"Second"},{"title":"Third"}]}',
        200,
      ),
    );
    await tester.pumpAndSettle();

    final second = tester.getTopLeft(find.text('Second'));
    final third = tester.getTopLeft(find.text('Third'));
    expect(third.dx, greaterThan(second.dx));
    expect(third.dy, equals(second.dy));
    expect(tester.takeException(), isNull);
  });
}
