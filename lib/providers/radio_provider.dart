import 'dart:async';
import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../models/song.dart';
import '../models/program.dart';
import '../models/news_item.dart';
import '../models/radio_config.dart';
import '../services/audio_service.dart';
import '../services/api_service.dart';
import '../services/preferences_service.dart';
import '../services/websocket_service.dart';

/// Provider principal para gestionar el estado de la aplicación
class RadioProvider with ChangeNotifier {
  // Servicios
  final AudioPlayerService _audioService = AudioPlayerService.getInstance();
  final ApiService _apiService = ApiService.getInstance();
  final WebSocketService _websocketService = WebSocketService.getInstance();
  PreferencesService? _preferencesService;

  // Estado del reproductor
  PlaybackState _playbackState = PlaybackState.stopped;
  Song? _currentSong;
  double _volume = AppConstants.defaultVolume;
  String _streamQuality = AppConstants.qualityHigh;

  // Datos
  List<Program> _programs = [];
  List<NewsItem> _news = [];
  RadioConfig? _config;
  bool _isLoadingPrograms = false;
  bool _isLoadingNews = false;
  bool _isLoadingSong = false;
  bool _isLoadingConfig = false;

  // Temporizador
  int? _sleepTimerMinutes;

  // Favoritos
  Set<String> _favorites = {};

  // Configuración
  String _language = 'es';
  ThemeMode _themeMode = ThemeMode.system;
  bool _notificationsEnabled = true;

  // Suscripción al WebSocket para actualizaciones en tiempo real
  StreamSubscription<Song>? _websocketSubscription;

  // Getters
  PlaybackState get playbackState => _playbackState;
  Song? get currentSong => _currentSong;
  double get volume => _volume;
  String get streamQuality => _streamQuality;
  List<Program> get programs => _programs;
  List<NewsItem> get news => _news;
  RadioConfig? get config => _config;
  bool get isLoadingPrograms => _isLoadingPrograms;
  bool get isLoadingNews => _isLoadingNews;
  bool get isLoadingSong => _isLoadingSong;
  bool get isLoadingConfig => _isLoadingConfig;
  int? get sleepTimerMinutes => _sleepTimerMinutes;
  Set<String> get favorites => _favorites;
  String get language => _language;
  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;

  bool get isPlaying => _playbackState == PlaybackState.playing;
  bool get isPaused => _playbackState == PlaybackState.paused;
  bool get isBuffering => _playbackState == PlaybackState.buffering;
  bool get hasSleepTimer => _sleepTimerMinutes != null;

  /// Inicializa el provider
  Future<void> initialize() async {
    // Esperar un poco para asegurarse de que Flutter esté completamente inicializado
    await Future.delayed(const Duration(milliseconds: 100));
    
    // Inicializar servicios
    await _audioService.initialize();
    _preferencesService = await PreferencesService.getInstance();

    // Cargar preferencias
    await _loadPreferences();

    // Escuchar cambios en el servicio de audio
    _audioService.playbackStateStream.listen((state) {
      _playbackState = state;
      notifyListeners();
    });

    _audioService.currentSongStream.listen((song) {
      _currentSong = song;
      notifyListeners();
    });

    _audioService.volumeStream.listen((vol) {
      _volume = vol;
      notifyListeners();
    });

    // Suscribirse a las actualizaciones de WebSocket
    _websocketSubscription = _websocketService.songStream.listen((song) {
      print('Canción recibida desde WebSocket: ${song.title} - ${song.artist}');
      _currentSong = song;
      _audioService.updateCurrentSong(song);
      _isLoadingSong = false;
      notifyListeners();
    });

    // Conectar WebSocket automáticamente al iniciar la app
    print('Iniciando conexión WebSocket automáticamente...');
    _isLoadingSong = true;
    _websocketService.connect();

    // Cargar datos iniciales
    await loadConfig();
    // await loadPrograms();
    // await loadNews();
  }

  /// Carga las preferencias guardadas
  Future<void> _loadPreferences() async {
    if (_preferencesService != null) {
      _volume = _preferencesService!.volume;
      _streamQuality = _preferencesService!.streamQuality;
      _language = _preferencesService!.language;
      _notificationsEnabled = _preferencesService!.notificationsEnabled;

      // Cargar favoritos
      _favorites = _preferencesService!.favorites.toSet();

      // Cargar tema
      final themeString = _preferencesService!.themeMode;
      _themeMode = _getThemeModeFromString(themeString);

      // Aplicar volumen y calidad
      await _audioService.setVolume(_volume);
      await _audioService.setStreamQuality(_streamQuality);

      notifyListeners();
    }
  }

  /// Reproduce el stream
  Future<void> play() async {
    await _audioService.play();
    print('Reproduciendo...');
  }

  /// Pausa la reproducción
  Future<void> pause() async {
    await _audioService.pause();
  }

  /// Detiene la reproducción
  Future<void> stop() async {
    await _audioService.stop();
  }

  /// Alterna entre play y pause
  Future<void> togglePlayPause() async {
    if (isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  /// Establece el volumen
  Future<void> setVolume(double value) async {
    _volume = value;
    await _audioService.setVolume(value);
    await _preferencesService?.setVolume(value);
    notifyListeners();
  }

  /// Cambia la calidad del streaming
  Future<void> setStreamQuality(String quality) async {
    _streamQuality = quality;
    await _audioService.setStreamQuality(quality);
    await _preferencesService?.setStreamQuality(quality);
    notifyListeners();
  }

  /// Configura el temporizador de apagado
  void setSleepTimer(int minutes) {
    _sleepTimerMinutes = minutes;
    _audioService.setSleepTimer(minutes);
    notifyListeners();
  }

  /// Cancela el temporizador de apagado
  void cancelSleepTimer() {
    _sleepTimerMinutes = null;
    _audioService.cancelSleepTimer();
    notifyListeners();
  }

  /// Carga la lista de programas
  Future<void> loadPrograms() async {
    _isLoadingPrograms = true;
    notifyListeners();

    try {
      _programs = await _apiService.getPrograms();
    } catch (e) {
      print('Error al cargar programas: $e');
    } finally {
      _isLoadingPrograms = false;
      notifyListeners();
    }
  }

  /// Carga la lista de noticias
  Future<void> loadNews() async {
    _isLoadingNews = true;
    notifyListeners();

    try {
      _news = await _apiService.getNews();
    } catch (e) {
      print('Error al cargar noticias: $e');
    } finally {
      _isLoadingNews = false;
      notifyListeners();
    }
  }

  /// Carga la configuración de la radio
  Future<void> loadConfig() async {
    _isLoadingConfig = true;
    notifyListeners();

    try {
      _config = await _apiService.getConfig();

      // Actualizar la URL de streaming en el AudioService si se obtuvo configuración
      if (_config != null && _config!.streamingUrl.isNotEmpty) {
        await _audioService.updateStreamingUrl(_config!.streamingUrl);
        print('URL de streaming actualizada: ${_config!.streamingUrl}');
      }
    } catch (e) {
      print('Error al cargar configuración: $e');
    } finally {
      _isLoadingConfig = false;
      notifyListeners();
    }
  }

  /// Obtiene la URL de streaming actual (de la config o del fallback)
  String get streamUrl {
    return _config?.streamingUrl ?? AppConstants.streamUrlHigh;
  }

  /// Agrega o quita una canción de favoritos
  Future<void> toggleFavorite(String songId) async {
    if (_favorites.contains(songId)) {
      _favorites.remove(songId);
      await _preferencesService?.removeFavorite(songId);
    } else {
      _favorites.add(songId);
      await _preferencesService?.addFavorite(songId);
    }
    notifyListeners();
  }

  /// Verifica si una canción es favorita
  bool isFavorite(String songId) {
    return _favorites.contains(songId);
  }

  /// Cambia el idioma
  Future<void> setLanguage(String lang) async {
    _language = lang;
    await _preferencesService?.setLanguage(lang);
    notifyListeners();
  }

  /// Cambia el modo de tema
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _preferencesService?.setThemeMode(_getStringFromThemeMode(mode));
    notifyListeners();
  }

  /// Cambia el estado de notificaciones
  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    await _preferencesService?.setNotificationsEnabled(enabled);
    notifyListeners();
  }

  /// Obtiene el modo de tema automático según la hora
  ThemeMode getAutomaticThemeMode() {
    final hour = DateTime.now().hour;
    // Tema oscuro de 6 PM a 6 AM
    if (hour >= 18 || hour < 6) {
      return ThemeMode.dark;
    } else {
      return ThemeMode.light;
    }
  }

  /// Convierte string a ThemeMode
  ThemeMode _getThemeModeFromString(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  /// Convierte ThemeMode a string
  String _getStringFromThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      default:
        return 'system';
    }
  }

  @override
  void dispose() {
    _websocketSubscription?.cancel();
    _websocketService.dispose();
    _audioService.dispose();
    super.dispose();
  }
}
