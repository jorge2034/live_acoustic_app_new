/// Modelo de datos para una canción
class Song {
  final String id;
  final String title;
  final String artist;
  final String? albumArt;
  final String? album;
  final DateTime? playedAt;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    this.albumArt,
    this.album,
    this.playedAt,
  });

  /// Crea una instancia de Song desde un JSON
  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Unknown Title',
      artist: json['artist'] ?? 'Unknown Artist',
      albumArt: json['album_art'] ?? json['albumArt'],
      album: json['album'],
      playedAt: json['played_at'] != null
          ? DateTime.parse(json['played_at'])
          : null,
    );
  }

  /// Convierte una instancia de Song a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album_art': albumArt,
      'album': album,
      'played_at': playedAt?.toIso8601String(),
    };
  }

  /// Crea una copia de Song con algunos campos modificados
  Song copyWith({
    String? id,
    String? title,
    String? artist,
    String? albumArt,
    String? album,
    DateTime? playedAt,
  }) {
    return Song(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      albumArt: albumArt ?? this.albumArt,
      album: album ?? this.album,
      playedAt: playedAt ?? this.playedAt,
    );
  }

  @override
  String toString() {
    return 'Song(id: $id, title: $title, artist: $artist)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Song && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
