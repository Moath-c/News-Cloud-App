import 'package:flutter/material.dart';

import '../models/article_model.dart';
import '../services/news_service.dart';
import '../widgets/category_chip.dart';
import '../widgets/news_card.dart';
import 'article_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.newsService,
    required this.themeMode,
    required this.onThemeChanged,
  });

  final NewsService? newsService;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _categories = [
    'All',
    'Business',
    'Technology',
    'Sports',
    'Health',
    'Science',
    'Entertainment',
  ];

  late final _newsService = widget.newsService ?? NewsService();
  String _category = 'All';
  List<ArticleModel>? _articles;
  String? _error;
  bool _loading = true;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  Future<void> _loadNews({bool refresh = false}) async {
    final requestId = ++_requestId;
    final category = _category;
    setState(() {
      _loading = true;
      _error = null;
      if (!refresh) _articles = null;
    });

    try {
      final articles = await _newsService.getNews(
        category,
        forceRefresh: refresh,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _articles = articles;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      final message = error is NewsLoadException
          ? error.message
          : 'Something went wrong while loading headlines.';
      setState(() {
        _loading = false;
        if (_articles == null) _error = message;
      });
      if (_articles != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('Refresh failed. $message')));
      }
    }
  }

  Future<void> _refreshNews() async {
    if (!_loading) await _loadNews(refresh: true);
  }

  void _selectCategory(String category) {
    if (_category == category) return;
    _category = category;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    _loadNews();
  }

  void _showArticle(ArticleModel article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ArticleDetailsScreen(article: article),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final appBarTitle = Text.rich(
      TextSpan(
        style: theme.textTheme.titleLarge!.copyWith(
          color: colors.onSurface,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.6,
        ),
        children: [
          const TextSpan(text: 'News'),
          TextSpan(
            text: 'Cloud',
            style: TextStyle(color: colors.primary),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Padding(
                padding: const EdgeInsets.all(7),
                child: Icon(
                  Icons.cloud_outlined,
                  size: 20,
                  color: colors.onPrimary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(child: appBarTitle),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _loading ? null : _refreshNews,
            tooltip: 'Refresh news',
            icon: const Icon(Icons.refresh_rounded),
          ),
          PopupMenuButton<ThemeMode>(
            tooltip: 'Appearance',
            icon: const Icon(Icons.contrast_rounded),
            onSelected: widget.onThemeChanged,
            itemBuilder: (context) => [
              CheckedPopupMenuItem(
                value: ThemeMode.system,
                checked: widget.themeMode == ThemeMode.system,
                child: const Text('System'),
              ),
              CheckedPopupMenuItem(
                value: ThemeMode.light,
                checked: widget.themeMode == ThemeMode.light,
                child: const Text('Light'),
              ),
              CheckedPopupMenuItem(
                value: ThemeMode.dark,
                checked: widget.themeMode == ThemeMode.dark,
                child: const Text('Dark'),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _refreshNews,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF14243B), Color(0xFF1B407A)],
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _category == 'All'
                                ? 'Top headlines'
                                : '$_category news',
                            style: theme.textTheme.headlineMedium!.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final category in _categories)
                            CategoryChip(
                              title: category,
                              isSelected: _category == category,
                              onTap: () => _selectCategory(category),
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      if (_loading && _articles != null) ...[
                        const LinearProgressIndicator(
                          semanticsLabel: 'Refreshing headlines',
                        ),
                        const SizedBox(height: 8),
                      ],
                      _buildFeed(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeed() {
    final theme = Theme.of(context);
    final articles = _articles;
    final error = _error;

    if (articles == null && error == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 56),
        child: Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading headlines'),
        ),
      );
    }
    if (articles == null || articles.isEmpty) {
      return Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: theme.colorScheme.surfaceContainerLowest,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
          child: Column(
            children: [
              Icon(
                error == null
                    ? Icons.newspaper_rounded
                    : Icons.cloud_off_rounded,
                size: 36,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                error == null ? 'No headlines yet' : 'Unable to load headlines',
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                error ?? 'Refresh or choose another category.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: _loading ? null : _refreshNews,
                child: Text(error == null ? 'Refresh' : 'Try again'),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const gap = 16.0;
        final columns = width >= 900 ? 3 : (width >= 600 ? 2 : 1);
        final cardWidth = (width - gap * (columns - 1)) / columns;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NewsCard(
              article: articles.first,
              onTap: () => _showArticle(articles.first),
              featured: true,
            ),
            if (articles.length > 1) ...[
              const SizedBox(height: gap),
              Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final article in articles.skip(1))
                    SizedBox(
                      width: cardWidth,
                      child: NewsCard(
                        article: article,
                        onTap: () => _showArticle(article),
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
