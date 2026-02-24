import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

/// Handler para reproducción de audio en segundo plano
class BackgroundAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentStreamUrl;

  BackgroundAudioHandler() {
    // Escuchar cambios en el estado del player
    _audioPlayer.playbackEventStream.listen((event) {
      _broadcastState();
    });

    // Escuchar cambios en la posición
    _audioPlayer.positionStream.listen((position) {
      playbackState.add(playbackState.value.copyWith(
        updatePosition: position,
      ));
    });

    // Estado inicial
    playbackState.add(PlaybackState(
      controls: [
        MediaControl.play,
      ],
      playing: false,
      processingState: AudioProcessingState.idle,
    ));
  }

  @override
  Future<void> play() async {
    try {
      print('🎶 [BackgroundAudioHandler] play() llamado');
      print('🎶 [BackgroundAudioHandler] _currentStreamUrl: $_currentStreamUrl');
      print('🎶 [BackgroundAudioHandler] processingState: ${_audioPlayer.processingState}');
      
      if (_currentStreamUrl != null) {
        if (_audioPlayer.processingState == ProcessingState.idle ||
            _audioPlayer.processingState == ProcessingState.completed) {
          print('🎶 [BackgroundAudioHandler] Configurando URL: $_currentStreamUrl');
          await _audioPlayer.setUrl(_currentStreamUrl!);
          print('✅ [BackgroundAudioHandler] URL configurada');
        }
        print('🎶 [BackgroundAudioHandler] Iniciando reproducción...');
        await _audioPlayer.play();
        print('✅ [BackgroundAudioHandler] Reproducción iniciada');
        _broadcastState();
      } else {
        print('❌ [BackgroundAudioHandler] _currentStreamUrl es null!');
      }
    } catch (e) {
      print('❌ [BackgroundAudioHandler] Error al reproducir: $e');
      print('❌ [BackgroundAudioHandler] Stack trace: ${StackTrace.current}');
    }
  }

  @override
  Future<void> pause() async {
    await _audioPlayer.pause();
    _broadcastState();
  }

  @override
  Future<void> stop() async {
    await _audioPlayer.stop();
    // NO hacer dispose() para poder volver a reproducir después
    playbackState.add(PlaybackState(
      controls: [MediaControl.play],
      playing: false,
      processingState: AudioProcessingState.idle,
    ));
  }

  /// Actualiza la URL del stream
  Future<void> setStreamUrl(String url) async {
    _currentStreamUrl = url;
    await _audioPlayer.setUrl(url);
  }

  /// Establece el volumen
  Future<void> setVolume(double volume) async {
    await _audioPlayer.setVolume(volume);
  }

  /// Actualiza la información de la canción en la notificación
  Future<void> updateMediaInfo(String title, String artist, {String? artUri}) async {
    mediaItem.add(MediaItem(
      id: 'studio94_stream',
      album: 'Studio94 Radio',
      title: title,
      artist: artist,
      artUri: artUri != null ? Uri.parse(artUri) : null,
      duration: null, // Stream en vivo no tiene duración
    ));
  }

  /// Transmite el estado actual
  void _broadcastState() {
    final playing = _audioPlayer.playing;
    final processingState = _mapProcessingState(_audioPlayer.processingState);

    playbackState.add(PlaybackState(
      controls: [
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.stop,
      ],
      systemActions: const {
        MediaAction.seek,
      },
      playing: playing,
      processingState: processingState,
      updatePosition: _audioPlayer.position,
    ));
  }

  AudioProcessingState _mapProcessingState(ProcessingState state) {
    switch (state) {
      case ProcessingState.idle:
        return AudioProcessingState.idle;
      case ProcessingState.loading:
        return AudioProcessingState.loading;
      case ProcessingState.buffering:
        return AudioProcessingState.buffering;
      case ProcessingState.ready:
        return AudioProcessingState.ready;
      case ProcessingState.completed:
        return AudioProcessingState.completed;
    }
  }

  @override
  Future<void> customAction(String name, [Map<String, dynamic>? extras]) async {
    if (name == 'setUrl') {
      await setStreamUrl(extras?['url'] ?? '');
    } else if (name == 'setVolume') {
      await setVolume(extras?['volume'] ?? 1.0);
    } else if (name == 'updateMedia') {
      await updateMediaInfo(
        extras?['title'] ?? 'Studio94 Radio',
        extras?['artist'] ?? 'En Vivo',
        artUri: extras?['artUri'],
      );
    }
  }

  /// Limpia los recursos cuando se cierra la app completamente
  Future<void> dispose() async {
    await _audioPlayer.dispose();
  }
}


