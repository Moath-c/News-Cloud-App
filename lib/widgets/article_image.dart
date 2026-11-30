import 'package:flutter/material.dart';

class ArticleImage extends StatelessWidget {
  const ArticleImage({super.key, required this.uri});

  final Uri? uri;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.primaryContainer,
      child: Center(
        child: Icon(
          Icons.newspaper_rounded,
          size: 48,
          color: colors.onPrimaryContainer,
          semanticLabel: 'Article image unavailable',
        ),
      ),
    );
    final imageUri = uri;
    if (imageUri == null) return placeholder;

    return Image.network(
      imageUri.toString(),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          layoutBuilder: (currentChild, previousChildren) => Stack(
            fit: StackFit.expand,
            children: [...previousChildren, ?currentChild],
          ),
          child: frame == null ? placeholder : child,
        );
      },
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}
