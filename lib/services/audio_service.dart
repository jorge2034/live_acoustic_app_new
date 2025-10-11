import 'dart:async';
import 'package:audio_service/audio_service.dart';
import '../constants/app_constants.dart';
import '../models/song.dart';
import 'background_audio_handler.dart';

/// Estados de reproducción
enum PlaybackState { stopped, playing, paused, buffering, error }

/// Servicio de audio para gestionar el streaming de la radio
class AudioPlayerService {
  static AudioPlayerService? _instance;
  BackgroundAudioHandler? _audioHandler;

  // Controladores de streams para notificar cambios
  final _playbackStateController =
      StreamController<PlaybackState>.broadcast();
  final _currentSongController = StreamController<Song?>.broadcast();
  final _volumeController = StreamController<double>.broadcast();

  // Estado actual
  PlaybackState _currentState = PlaybackState.stopped;
  Song? _currentSong;
  double _currentVolume = AppConstants.defaultVolume;
  String _currentQuality = AppConstants.qualityHigh;
  Timer? _sleepTimer;

  // Getters para los streams
  Stream<PlaybackState> get playbackStateStream =>
      _playbackStateController.stream;
  Stream<Song?> get currentSongStream => _currentSongController.stream;
  Stream<double> get volumeStream => _volumeController.stream;

  // Getters para el estado actual
  PlaybackState get currentState => _currentState;
  Song? get currentSong => _currentSong;
  double get volume => _currentVolume;
  bool get isPlaying => _currentState == PlaybackState.playing;
  bool get isPaused => _currentState == PlaybackState.paused;

  AudioPlayerService._();

  /// Obtiene la instancia singleton del servicio
  static AudioPlayerService getInstance() {
    _instance ??= AudioPlayerService._();
    return _instance!;
  }

  /// Inicializa el servicio de audio con soporte de segundo plano
  Future<void> initialize() async {
    // Inicializar el audio handler para segundo plano
    _audioHandler = await AudioService.init(
      builder: () => BackgroundAudioHandler(),
      config: AudioServiceConfig(
        androidNotificationChannelId: 'studio94_radio_channel',
        androidNotificationChannelName: 'Studio94 Radio',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        androidNotificationIcon: 'mipmap/ic_launcher',
      ),
    );

    // Escuchar cambios en el estado del handler
    _audioHandler?.playbackState.listen((state) {
      if (state.playing) {
        _updatePlaybackState(PlaybackState.playing);
      } else if (state.processingState == AudioProcessingState.buffering) {
        _updatePlaybackState(PlaybackState.buffering);
      } else if (state.processingState == AudioProcessingState.ready) {
        _updatePlaybackState(PlaybackState.paused);
      } else if (state.processingState == AudioProcessingState.idle) {
        _updatePlaybackState(PlaybackState.stopped);
      }
    });

    // Configurar URL inicial
    await _audioHandler?.customAction('setUrl', {'url': _getStreamUrl()});

    // Configurar volumen inicial
    await _audioHandler?.customAction('setVolume', {'volume': _currentVolume});

    // Configurar metadata inicial
    await _audioHandler?.customAction('updateMedia', {
      'title': 'Studio94 Radio',
      'artist': 'En Vivo',
    });
  }

  /// Obtiene la URL del stream según la calidad seleccionada
  String _getStreamUrl() {
    switch (_currentQuality) {
      case AppConstants.qualityHigh:
        return AppConstants.streamUrlHigh;
      case AppConstants.qualityMedium:
        return AppConstants.streamUrlMedium;
      case AppConstants.qualityLow:
        return AppConstants.streamUrlLow;
      default:
        return AppConstants.streamUrlHigh;
    }
  }

  /// Reproduce el stream de radio
  Future<void> play() async {
    try {
      _updatePlaybackState(PlaybackState.buffering);
      await _audioHandler?.play();
    } catch (e) {
      _updatePlaybackState(PlaybackState.error);
      print('Error al reproducir: $e');
      rethrow;
    }
  }

  /// Pausa la reproducción
  Future<void> pause() async {
    try {
      await _audioHandler?.pause();
      _updatePlaybackState(PlaybackState.paused);
    } catch (e) {
      print('Error al pausar: $e');
      rethrow;
    }
  }

  /// Detiene la reproducción completamente
  Future<void> stop() async {
    try {
      await _audioHandler?.stop();
      _updatePlaybackState(PlaybackState.stopped);
      _currentSong = null;
      _currentSongController.add(null);
    } catch (e) {
      print('Error al detener: $e');
      rethrow;
    }
  }

  /// Alterna entre play y pause
  Future<void> togglePlayPause() async {
    if (_currentState == PlaybackState.playing) {
      await pause();
    } else {
      await play();
    }
  }

  /// Establece el volumen (0.0 - 1.0)
  Future<void> setVolume(double volume) async {
    _currentVolume = volume.clamp(0.0, 1.0);
    await _audioHandler?.customAction('setVolume', {'volume': _currentVolume});
    _volumeController.add(_currentVolume);
  }

  /// Cambia la calidad del streaming
  Future<void> setStreamQuality(String quality) async {
    if (_currentQuality != quality) {
      final wasPlaying = _currentState == PlaybackState.playing;
      _currentQuality = quality;

      await _audioHandler?.customAction('setUrl', {'url': _getStreamUrl()});

      if (wasPlaying) {
        await stop();
        await Future.delayed(const Duration(milliseconds: 500));
        await play();
      }
    }
  }

  /// Actualiza la información de la canción actual
  void updateCurrentSong(Song song) {
    _currentSong = song;
    _currentSongController.add(song);

    // Actualizar la notificación con la información de la canción
    _audioHandler?.customAction('updateMedia', {
      'title': song.title,
      'artist': song.artist,
      'artUri': song.albumArt,
    });
  }

  /// Configura un temporizador de apagado automático
  void setSleepTimer(int minutes) {
    // Cancelar temporizador anterior si existe
    _sleepTimer?.cancel();

    if (minutes > 0) {
      _sleepTimer = Timer(Duration(minutes: minutes), () {
        stop();
      });
    }
  }

  /// Cancela el temporizador de apagado automático
  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
  }

  /// Verifica si hay un temporizador activo
  bool get hasSleepTimer => _sleepTimer != null && _sleepTimer!.isActive;

  /// Actualiza el estado de reproducción y notifica a los listeners
  void _updatePlaybackState(PlaybackState state) {
    _currentState = state;
    _playbackStateController.add(state);
  }

  /// Limpia los recursos del servicio
  Future<void> dispose() async {
    _sleepTimer?.cancel();
    await _playbackStateController.close();
    await _currentSongController.close();
    await _volumeController.close();
  }
}
