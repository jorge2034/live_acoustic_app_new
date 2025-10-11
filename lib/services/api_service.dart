import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../models/song.dart';
import '../models/program.dart';
import '../models/news_item.dart';

/// Servicio para consumir la API de Studio94
class ApiService {
  static ApiService? _instance;

  ApiService._();

  /// Obtiene la instancia singleton del servicio
  static ApiService getInstance() {
    _instance ??= ApiService._();
    return _instance!;
  }

  /// Obtiene la información de la canción actual
  Future<Song?> getCurrentSong() async {
    try {
      final response = await http
          .get(Uri.parse(AppConstants.metadataApiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Parsear la respuesta de la API de radiostreambo.live
        final nowPlaying = data['now_playing'];
        if (nowPlaying != null && nowPlaying['song'] != null) {
          final songData = nowPlaying['song'];
          final playedAt = nowPlaying['played_at'];

          return Song(
            id: songData['id'] ??
                DateTime.now().millisecondsSinceEpoch.toString(),
            title: songData['title'] ?? 'Studio94 Radio',
            artist:
                songData['artist']?.replaceAll('Now On Air: ', '') ?? 'En Vivo',
            albumArt: songData['art'],
            playedAt: playedAt != null
                ? DateTime.fromMillisecondsSinceEpoch(playedAt * 1000)
                : DateTime.now(),
          );
        }
        return _getDummySong();
      } else {
        print('Error al obtener canción actual: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Excepción al obtener canción actual: $e');
      // Retornar una canción de ejemplo en caso de error
      return _getDummySong();
    }
  }

  /// Obtiene la lista de programas
  Future<List<Program>> getPrograms() async {
    try {
      final response = await http
          .get(Uri.parse(AppConstants.programsApiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Program.fromJson(json)).toList();
      } else {
        print('Error al obtener programas: ${response.statusCode}');
        return _getDummyPrograms();
      }
    } catch (e) {
      print('Excepción al obtener programas: $e');
      // Retornar programas de ejemplo en caso de error
      return _getDummyPrograms();
    }
  }

  /// Obtiene la lista de noticias
  Future<List<NewsItem>> getNews() async {
    try {
      final response = await http
          .get(Uri.parse(AppConstants.newsApiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => NewsItem.fromJson(json)).toList();
      } else {
        print('Error al obtener noticias: ${response.statusCode}');
        return _getDummyNews();
      }
    } catch (e) {
      print('Excepción al obtener noticias: $e');
      // Retornar noticias de ejemplo en caso de error
      return _getDummyNews();
    }
  }

  // Métodos para datos de ejemplo (dummy data) cuando no hay API disponible

  Song _getDummySong() {
    return Song(
      id: '1',
      title: 'Studio94 Radio',
      artist: 'En Vivo',
      albumArt: null,
      playedAt: DateTime.now(),
    );
  }

  List<Program> _getDummyPrograms() {
    return [
      Program(
        id: '1',
        name: 'Morning Vibes',
        description: 'Comienza tu día con la mejor música',
        host: 'DJ Carlos',
        dayOfWeek: 'Lunes',
        startTime: '06:00',
        endTime: '10:00',
        tags: ['Música', 'Mañana', 'Variado'],
      ),
      Program(
        id: '2',
        name: 'Hits del Mediodía',
        description: 'Los mejores éxitos del momento',
        host: 'María Fernanda',
        dayOfWeek: 'Lunes',
        startTime: '12:00',
        endTime: '14:00',
        tags: ['Top Hits', 'Pop', 'Rock'],
      ),
      Program(
        id: '3',
        name: 'Tarde Musical',
        description: 'Música para acompañar tu tarde',
        host: 'DJ Roberto',
        dayOfWeek: 'Lunes',
        startTime: '15:00',
        endTime: '19:00',
        tags: ['Variado', 'Tarde'],
      ),
      Program(
        id: '4',
        name: 'Night Sessions',
        description: 'Las mejores sesiones de música electrónica',
        host: 'DJ Alex',
        dayOfWeek: 'Viernes',
        startTime: '22:00',
        endTime: '02:00',
        tags: ['Electrónica', 'Dance', 'Noche'],
      ),
      Program(
        id: '5',
        name: 'Fines de Semana Retro',
        description: 'Los clásicos que nunca pasan de moda',
        host: 'Laura Sánchez',
        dayOfWeek: 'Sábado',
        startTime: '10:00',
        endTime: '14:00',
        tags: ['Retro', 'Clásicos', '80s', '90s'],
      ),
    ];
  }

  List<NewsItem> _getDummyNews() {
    return [
      NewsItem(
        id: '1',
        title: 'Nuevo programa en Studio94',
        content:
            'Estamos emocionados de anunciar el lanzamiento de nuestro nuevo programa "Night Sessions" todos los viernes a las 10 PM.',
        publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
        category: 'Programación',
        author: 'Equipo Studio94',
      ),
      NewsItem(
        id: '2',
        title: 'Entrevista exclusiva con artista internacional',
        content:
            'Esta semana tendremos una entrevista exclusiva con uno de los artistas más importantes de la escena musical actual.',
        publishedAt: DateTime.now().subtract(const Duration(days: 1)),
        category: 'Entrevistas',
        author: 'María Fernanda',
      ),
      NewsItem(
        id: '3',
        title: 'Concurso: Gana entradas para el concierto del año',
        content:
            'Participa en nuestro concurso y gana entradas VIP para el concierto más esperado del año. Escucha los detalles en nuestros programas.',
        publishedAt: DateTime.now().subtract(const Duration(days: 2)),
        category: 'Concursos',
        author: 'Equipo Studio94',
      ),
      NewsItem(
        id: '4',
        title: 'Top 10 canciones más pedidas de la semana',
        content:
            'Descubre cuáles fueron las canciones más solicitadas por nuestros oyentes durante esta semana.',
        publishedAt: DateTime.now().subtract(const Duration(days: 3)),
        category: 'Rankings',
        author: 'DJ Carlos',
      ),
    ];
  }
}
