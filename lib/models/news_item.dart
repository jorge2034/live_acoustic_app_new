/// Modelo de datos para una noticia o novedad
class NewsItem {
  final String id;
  final String title;
  final String content;
  final String? imageUrl;
  final DateTime publishedAt;
  final String? category;
  final String? author;
  final String? url; // URL externa si es necesario

  NewsItem({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.publishedAt,
    this.category,
    this.author,
    this.url,
  });

  /// Crea una instancia de NewsItem desde un JSON
  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Untitled',
      content: json['content'] ?? '',
      imageUrl: json['image_url'] ?? json['imageUrl'],
      publishedAt: json['published_at'] != null
          ? DateTime.parse(json['published_at'])
          : DateTime.now(),
      category: json['category'],
      author: json['author'],
      url: json['url'],
    );
  }

  /// Convierte una instancia de NewsItem a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'image_url': imageUrl,
      'published_at': publishedAt.toIso8601String(),
      'category': category,
      'author': author,
      'url': url,
    };
  }

  /// Obtiene una fecha formateada de forma amigable
  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(publishedAt);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Ahora';
        }
        return 'Hace ${difference.inMinutes} minuto${difference.inMinutes > 1 ? 's' : ''}';
      }
      return 'Hace ${difference.inHours} hora${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inDays == 1) {
      return 'Ayer';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays} días';
    } else {
      return '${publishedAt.day}/${publishedAt.month}/${publishedAt.year}';
    }
  }

  @override
  String toString() {
    return 'NewsItem(id: $id, title: $title, publishedAt: $publishedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NewsItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
