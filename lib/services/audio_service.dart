import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import '../constants/app_constants.dart';
import '../models/song.dart';
import 'background_audio_handler.dart';

/// Estados de reproducción
enum PlaybackState { stopped, playing, paused, buffering, error }

/// Servicio de audio para gestionar el streaming de la radio
class AudioPlayerService {
  static AudioPlayerService? _instance;
  BackgroundAudioHandler? _audioHandler;
  AudioPlayer?
      _fallbackPlayer; // Reproductor alternativo si audio_service falla
  bool _useAudioService =
      true; // Flag para saber si usar audio_service o fallback

  // Controladores de streams para notificar cambios
  final _playbackStateController = StreamController<PlaybackState>.broadcast();
  final _currentSongController = StreamController<Song?>.broadcast();
  final _volumeController = StreamController<double>.broadcast();

  // Estado actual
  PlaybackState _currentState = PlaybackState.stopped;
  Song? _currentSong;
  double _currentVolume = AppConstants.defaultVolume;
  String _currentQuality = AppConstants.qualityHigh;
  String? _dynamicStreamUrl; // URL dinámica desde la configuración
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
    print('📱 [AudioService] Iniciando inicialización...');

    try {
      // PASO 1: Configurar AudioSession primero (MUY IMPORTANTE)
      print('🔧 [AudioService] Configurando AudioSession...');
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      print('✅ [AudioService] AudioSession configurado');

      // PASO 2: Inicializar AudioService
      print('🎬 [AudioService] Inicializando AudioService...');
      _audioHandler = await AudioService.init(
        builder: () => BackgroundAudioHandler(),
        config: const AudioServiceConfig(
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
      await _audioHandler
          ?.customAction('setVolume', {'volume': _currentVolume});

      // Configurar metadata inicial
      await _audioHandler?.customAction('updateMedia', {
        'title': 'Studio94 Radio',
        'artist': 'En Vivo',
      });

      _useAudioService = true;
      print(
          '✅ [AudioService] AudioService inicializado correctamente con soporte de segundo plano');
    } catch (e) {
      print('⚠️ [AudioService] Error al inicializar AudioService: $e');
      print(
          '🔄 [AudioService] Usando reproductor alternativo sin segundo plano');

      // Inicializar el reproductor alternativo
      _useAudioService = false;
      _fallbackPlayer = AudioPlayer();

      // Escuchar cambios en el estado del reproductor
      _fallbackPlayer?.playbackEventStream.listen((event) {
        if (_fallbackPlayer!.playing) {
          _updatePlaybackState(PlaybackState.playing);
        } else if (_fallbackPlayer!.processingState ==
            ProcessingState.buffering) {
          _updatePlaybackState(PlaybackState.buffering);
        } else if (_fallbackPlayer!.processingState == ProcessingState.ready) {
          _updatePlaybackState(PlaybackState.paused);
        } else if (_fallbackPlayer!.processingState == ProcessingState.idle) {
          _updatePlaybackState(PlaybackState.stopped);
        }
      });

      // Configurar volumen inicial
      await _fallbackPlayer?.setVolume(_currentVolume);

      print('✅ [AudioService] Reproductor alternativo inicializado');
    }
  }

  /// Actualiza la URL de streaming dinámica
  Future<void> updateStreamingUrl(String url) async {
    _dynamicStreamUrl = url;
    // Actualizar la URL en el audio handler si ya está inicializado
    if (_useAudioService && _audioHandler != null) {
      await _audioHandler?.customAction('setUrl', {'url': _getStreamUrl()});
    }
    // Para el fallback player, la URL se configurará en el próximo play()
  }

  /// Obtiene la URL del stream según la calidad seleccionada
  String _getStreamUrl() {
    // Si hay una URL dinámica desde la configuración, usarla
    if (_dynamicStreamUrl != null && _dynamicStreamUrl!.isNotEmpty) {
      return _dynamicStreamUrl!;
    }

    // Fallback a las URLs por calidad de las constantes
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
      print('🎵 [AudioService] Intentando reproducir...');
      print('🎵 [AudioService] _useAudioService: $_useAudioService');

      _updatePlaybackState(PlaybackState.buffering);

      if (_useAudioService && _audioHandler != null) {
        print('🎵 [AudioService] Usando AudioService...');
        await _audioHandler?.play();
      } else if (_fallbackPlayer != null) {
        print('🎵 [AudioService] Usando reproductor alternativo...');
        final url = _getStreamUrl();
        print('🎵 [AudioService] URL: $url');

        // Configurar la URL si es necesario
        if (_fallbackPlayer!.processingState == ProcessingState.idle ||
            _fallbackPlayer!.processingState == ProcessingState.completed) {
          print('🎵 [AudioService] Configurando URL...');
          await _fallbackPlayer!.setUrl(url);
        }

        print('🎵 [AudioService] Iniciando reproducción...');
        await _fallbackPlayer!.play();
      } else {
        print('❌ [AudioService] No hay reproductor disponible');
        _updatePlaybackState(PlaybackState.error);
        return;
      }

      print('✅ [AudioService] Reproducción iniciada');
    } catch (e) {
      _updatePlaybackState(PlaybackState.error);
      print('❌ [AudioService] Error al reproducir: $e');
      print('❌ [AudioService] Stack trace: ${StackTrace.current}');
      rethrow;
    }
  }

  /// Pausa la reproducción
  Future<void> pause() async {
    try {
      if (_useAudioService && _audioHandler != null) {
        await _audioHandler?.pause();
      } else if (_fallbackPlayer != null) {
        await _fallbackPlayer?.pause();
      }
      _updatePlaybackState(PlaybackState.paused);
    } catch (e) {
      print('Error al pausar: $e');
      rethrow;
    }
  }

  /// Detiene la reproducción completamente
  Future<void> stop() async {
    try {
      if (_useAudioService && _audioHandler != null) {
        await _audioHandler?.stop();
      } else if (_fallbackPlayer != null) {
        await _fallbackPlayer?.stop();
      }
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

    if (_useAudioService && _audioHandler != null) {
      await _audioHandler
          ?.customAction('setVolume', {'volume': _currentVolume});
    } else if (_fallbackPlayer != null) {
      await _fallbackPlayer?.setVolume(_currentVolume);
    }

    _volumeController.add(_currentVolume);
  }

  /// Cambia la calidad del streaming
  Future<void> setStreamQuality(String quality) async {
    if (_currentQuality != quality) {
      final wasPlaying = _currentState == PlaybackState.playing;
      _currentQuality = quality;

      if (_useAudioService && _audioHandler != null) {
        await _audioHandler?.customAction('setUrl', {'url': _getStreamUrl()});
      }
      // Para el fallback player, la URL se configurará en el próximo play()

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

    // Actualizar la notificación con la información de la canción (solo si usa AudioService)
    if (_useAudioService && _audioHandler != null) {
      _audioHandler?.customAction('updateMedia', {
        'title': song.title,
        'artist': song.artist,
        'artUri': song.albumArt,
      });
    }
    // El fallback player no tiene notificaciones, así que solo actualizamos el estado interno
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
    await _fallbackPlayer?.dispose();
    await _playbackStateController.close();
    await _currentSongController.close();
    await _volumeController.close();
  }
}
