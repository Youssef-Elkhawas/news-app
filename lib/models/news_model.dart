class NewsModel {
  final String title;
  final String description;
  final String imgURL;
  final String url;
  final String? publishedAt;
  final String author;

  NewsModel({
    required this.title,
    required this.description,
    required this.imgURL,
    required this.url,
    required this.publishedAt,
    required this.author,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imgURL: json['urlToImage'] as String? ?? _fallbackImage,
      url: json['url'] as String? ?? 'https://www.google.com',
      publishedAt: json['publishedAt'] as String?,
      author: json['author'] as String? ?? 'undefined author',
    );
  }

  static const String _fallbackImage =
      'https://ichef.bbci.co.uk/ace/standard/2048/cpsprodpb/3b89/live/60e7ae50-03dc-11f0-a387-437e2fb661fc.jpg';
}
