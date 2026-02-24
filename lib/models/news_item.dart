/// Modelo de datos para una noticia o novedad
class NewsItem {
  final int id;
  final String title;
  final String slug;
  final String category;
  final String body; // HTML content
  final String? image;
  final bool isPublished;
  final DateTime publishedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  NewsItem({
    required this.id,
    required this.title,
    required this.slug,
    required this.category,
    required this.body,
    this.image,
    required this.isPublished,
    required this.publishedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Crea una instancia de NewsItem desde un JSON
  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Sin título',
      slug: json['slug'] ?? '',
      category: json['category'] ?? 'Noticias',
      body: json['body'] ?? '',
      image: json['image'],
      isPublished: json['is_published'] ?? true,
      publishedAt: json['published_at'] != null
          ? DateTime.parse(json['published_at'])
          : DateTime.now(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  /// Convierte una instancia de NewsItem a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      'category': category,
      'body': body,
      'image': image,
      'is_published': isPublished,
      'published_at': publishedAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Extrae el texto plano del HTML body (para vista previa)
  String get plainTextContent {
    if (body.isEmpty) return '';
    // Remove HTML tags
    return body
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();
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
    return 'NewsItem(id: $id, title: $title, category: $category, publishedAt: $publishedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NewsItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
