class ArticleModel {
  final String title;
  final String description;
  final String category;
  final String source;
  final String? imageUrl;
  final String? url;
  final DateTime? publishedAt;

  const ArticleModel({
    required this.title,
    required this.description,
    required this.category,
    required this.source,
    this.imageUrl,
    this.url,
    this.publishedAt,
  });

  Uri? get originalUri => _webUri(url);
  Uri? get imageUri => _webUri(imageUrl);

  factory ArticleModel.fromJson(Map<String, dynamic> json, String category) {
    final source = json['source'];
    return ArticleModel(
      title: _text(json['title']) ?? 'Untitled',
      description: _text(json['description']) ?? '',
      category: category == 'All' ? 'General' : category,
      source:
          (source is Map ? _text(source['name']) : null) ?? 'Unknown source',
      imageUrl: _text(json['image']),
      url: _text(json['url']),
      publishedAt: DateTime.tryParse(_text(json['publishedAt']) ?? ''),
    );
  }

  static String? _text(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;
    return value.trim();
  }

  static Uri? _webUri(String? value) {
    final uri = Uri.tryParse(value ?? '');
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      return null;
    }
    return uri;
  }
}
