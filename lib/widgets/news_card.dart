import 'package:flutter/material.dart';

import '../models/article_model.dart';
import 'article_image.dart';
import 'article_metadata.dart';

class NewsCard extends StatelessWidget {
  const NewsCard({
    super.key,
    required this.article,
    required this.onTap,
    this.featured = false,
  });

  final ArticleModel article;
  final VoidCallback onTap;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final copy = Padding(
      padding: EdgeInsets.all(featured ? 20 : 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            article.category.toUpperCase(),
            style: theme.textTheme.labelMedium!.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            article.title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style:
                (featured
                        ? theme.textTheme.headlineSmall!
                        : theme.textTheme.titleLarge!)
                    .copyWith(fontWeight: FontWeight.w800, height: 1.15),
          ),
          if (article.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              article.description,
              maxLines: featured ? 3 : 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: ArticleMetadata(article: article)),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, color: colors.primary),
            ],
          ),
        ],
      ),
    );

    final image = AspectRatio(
      aspectRatio: featured ? 16 / 8 : 16 / 7,
      child: ArticleImage(uri: article.imageUri),
    );

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (featured && constraints.maxWidth >= 640) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: ArticleImage(uri: article.imageUri)),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 250),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: copy,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [image, copy],
            );
          },
        ),
      ),
    );
  }
}
