import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../models/song.dart';
import '../models/program.dart';
import '../models/news_item.dart';
import '../models/radio_config.dart';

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
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        // La API retorna la estructura con 'data'
        if (jsonResponse.containsKey('data')) {
          final List<dynamic> data = jsonResponse['data'];
          return data.map((json) => Program.fromJson(json)).toList();
        } else {
          print('Respuesta de API no tiene el formato esperado');
          return _getDummyPrograms();
        }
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

  /// Obtiene la lista de noticias (con soporte para paginación)
  Future<List<NewsItem>> getNews({int page = 1}) async {
    try {
      final url = page == 1
          ? AppConstants.newsApiUrl
          : '${AppConstants.newsApiUrl}?page=$page';

      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        // La API retorna la estructura paginada con 'data', 'links' y 'meta'
        if (jsonResponse.containsKey('data')) {
          print('Response News: ${jsonResponse}');
          final List<dynamic> data = jsonResponse['data'];
          return data.map((json) => NewsItem.fromJson(json)).toList();
        } else {
          print('Respuesta de API no tiene el formato esperado');
          return _getDummyNews();
        }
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

  /// Obtiene la configuración de la radio
  Future<RadioConfig?> getConfig() async {
    try {
      final response = await http
          .get(Uri.parse(AppConstants.configApiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        // La API retorna la estructura con 'data'
        if (jsonResponse.containsKey('data')) {
          final Map<String, dynamic> data = jsonResponse['data'];
          return RadioConfig.fromJson(data);
        } else {
          print('Respuesta de API no tiene el formato esperado');
          return null;
        }
      } else {
        print('Error al obtener configuración: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Excepción al obtener configuración: $e');
      return null;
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
        id: 1,
        title: 'Buenos Días Studio 94',
        subtitle: 'El mejor inicio para tu día',
        description:
            'Despierta con energía y buena música. Noticias, entretenimiento y las mejores canciones para comenzar tu mañana.',
        host: 'DJ Carlos',
        days: ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes'],
        startTime: '06:00',
        endTime: '10:00',
        tags: ['Música', 'Mañana', 'Noticias'],
        isActive: true,
      ),
      Program(
        id: 2,
        title: 'La Hora del Almuerzo',
        subtitle: 'Música y diversión al mediodía',
        description:
            'Acompaña tu almuerzo con los mejores éxitos del momento y concursos exclusivos.',
        host: 'María Fernanda',
        days: ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes'],
        startTime: '12:00',
        endTime: '14:00',
        tags: ['Top Hits', 'Pop', 'Concursos'],
        isActive: true,
      ),
      Program(
        id: 3,
        title: 'Tarde Musical',
        subtitle: 'Los clásicos que nunca pasan de moda',
        description:
            'Disfruta de una selección especial de música clásica y éxitos inolvidables.',
        host: 'DJ Roberto',
        days: ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes'],
        startTime: '15:00',
        endTime: '18:00',
        tags: ['Variado', 'Tarde', 'Clásicos'],
        isActive: true,
      ),
      Program(
        id: 4,
        title: 'Night Sessions',
        subtitle: 'Las mejores sesiones nocturnas',
        description: 'La mejor música electrónica y dance para tu noche.',
        host: 'DJ Alex',
        days: ['Viernes', 'Sábado'],
        startTime: '22:00',
        endTime: '02:00',
        tags: ['Electrónica', 'Dance', 'Noche'],
        isActive: true,
      ),
      Program(
        id: 5,
        title: 'Fin de Semana Musical',
        subtitle: 'Música para disfrutar tu fin de semana',
        description:
            'Una programación especial con los éxitos más populares y música variada.',
        host: 'Laura Sánchez',
        days: ['Sábado', 'Domingo'],
        startTime: '10:00',
        endTime: '14:00',
        tags: ['Retro', 'Clásicos', 'Variado'],
        isActive: true,
      ),
    ];
  }

  List<NewsItem> _getDummyNews() {
    final now = DateTime.now();
    return [
      NewsItem(
        id: 1,
        title: 'Nuevo programa en Studio94',
        slug: 'nuevo-programa-en-studio94',
        category: 'Programación',
        body:
            '<p>Estamos emocionados de anunciar el lanzamiento de nuestro nuevo programa "Night Sessions" todos los viernes a las 10 PM.</p>',
        publishedAt: now.subtract(const Duration(hours: 2)),
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
        isPublished: true,
      ),
      NewsItem(
        id: 2,
        title: 'Entrevista exclusiva con artista internacional',
        slug: 'entrevista-exclusiva-con-artista-internacional',
        category: 'Entrevistas',
        body:
            '<p>Esta semana tendremos una entrevista exclusiva con uno de los artistas más importantes de la escena musical actual.</p>',
        publishedAt: now.subtract(const Duration(days: 1)),
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
        isPublished: true,
      ),
      NewsItem(
        id: 3,
        title: 'Concurso: Gana entradas para el concierto del año',
        slug: 'concurso-gana-entradas-para-el-concierto-del-ano',
        category: 'Concursos',
        body:
            '<p>Participa en nuestro concurso y gana entradas VIP para el concierto más esperado del año. Escucha los detalles en nuestros programas.</p>',
        publishedAt: now.subtract(const Duration(days: 2)),
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 2)),
        isPublished: true,
      ),
      NewsItem(
        id: 4,
        title: 'Top 10 canciones más pedidas de la semana',
        slug: 'top-10-canciones-mas-pedidas-de-la-semana',
        category: 'Rankings',
        body:
            '<p>Descubre cuáles fueron las canciones más solicitadas por nuestros oyentes durante esta semana.</p>',
        publishedAt: now.subtract(const Duration(days: 3)),
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 3)),
        isPublished: true,
      ),
    ];
  }
}
