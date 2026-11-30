import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/article_model.dart';
import '../widgets/article_image.dart';
import '../widgets/article_metadata.dart';

class ArticleDetailsScreen extends StatelessWidget {
  const ArticleDetailsScreen({super.key, required this.article});

  final ArticleModel article;

  Future<void> _openArticle(BuildContext context, Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException {
      // The device could not hand the link off to a browser.
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open the article in a browser.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final uri = article.originalUri;

    return Scaffold(
      appBar: AppBar(title: const Text('Article')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.category.toUpperCase(),
                      style: theme.textTheme.labelLarge!.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      article.title,
                      style: theme.textTheme.headlineMedium!.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ArticleMetadata(article: article),
                    const SizedBox(height: 24),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: ArticleImage(uri: article.imageUri),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SelectableText(
                      article.description.isEmpty
                          ? 'A summary is unavailable.'
                          : article.description,
                      style: theme.textTheme.bodyLarge!.copyWith(height: 1.65),
                    ),
                    const SizedBox(height: 24),
                    if (uri == null)
                      const Text('Original article link unavailable.')
                    else
                      FilledButton.icon(
                        onPressed: () => _openArticle(context, uri),
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: const Text('Open original article'),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
