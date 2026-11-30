import 'package:flutter/material.dart';

import '../models/article_model.dart';

class ArticleMetadata extends StatelessWidget {
  const ArticleMetadata({super.key, required this.article});

  final ArticleModel article;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final publishedAt = article.publishedAt?.toLocal();
    final localizations = MaterialLocalizations.of(context);
    final date = publishedAt == null
        ? 'Date unavailable'
        : '${localizations.formatMediumDate(publishedAt)}, '
              '${localizations.formatYear(publishedAt)}';

    return DefaultTextStyle(
      style: theme.textTheme.bodySmall!.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Icon(Icons.language_rounded, size: 15),
          Text(article.source),
          Text('•  $date'),
        ],
      ),
    );
  }
}
