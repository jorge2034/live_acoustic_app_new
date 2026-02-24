import 'dart:async';
import 'dart:convert';
import 'package:studio94/constants/app_constants.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/song.dart';

/// Servicio para manejar la conexión WebSocket de nowplaying en tiempo real
class WebSocketService {
  static WebSocketService? _instance;
  WebSocketChannel? _channel;
  StreamSubscription? _channelSubscription;

  // Controlador para emitir actualizaciones de canciones
  final _songController = StreamController<Song>.broadcast();
  Stream<Song> get songStream => _songController.stream;

  // Estado de conexión
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  // Flag para prevenir conexiones concurrentes
  bool _isConnecting = false;

  // Timer para reconexión automática
  Timer? _reconnectTimer;
  static const _reconnectDelay = Duration(seconds: 5);

  // URL del WebSocket
  static const _wsUrl = AppConstants.websocketUrl;
  static const _stationId = AppConstants.websocketStationId;

  WebSocketService._();

  /// Obtiene la instancia singleton del servicio
  static WebSocketService getInstance() {
    _instance ??= WebSocketService._();
    return _instance!;
  }

  /// Conecta al WebSocket
  Future<void> connect() async {
    // Ya está conectado o conectándose
    if (_isConnected) {
      print('WebSocket ya está conectado');
      return;
    }

    if (_isConnecting) {
      print('WebSocket ya se está conectando, espere...');
      return;
    }

    // Verificar que el controller esté activo
    if (_songController.isClosed) {
      print('ERROR: StreamController está cerrado, no se puede conectar');
      return;
    }

    _isConnecting = true;

    try {
      // Cerrar conexión anterior si existe (sin cerrar el controller)
      await _closeConnection();

      print('Conectando a WebSocket: $_wsUrl');

      // Crear nueva conexión
      _channel = WebSocketChannel.connect(Uri.parse(_wsUrl));

      // Esperar a que la conexión esté lista
      await _channel!.ready;

      print('WebSocket conectado exitosamente');
      _isConnected = true;
      _isConnecting = false;

      // Pequeño delay para asegurar que el sink esté listo
      await Future.delayed(const Duration(milliseconds: 100));

      // Suscribirse a la estación
      _sendSubscription();

      // Escuchar mensajes
      _channelSubscription = _channel!.stream.listen(
        _handleMessage,
        onError: (error) {
          print('Error en stream WebSocket: $error');
          _handleDisconnect();
        },
        onDone: () {
          print('Stream WebSocket cerrado');
          _handleDisconnect();
        },
        cancelOnError: false, // No cancelar en error, solo loguear
      );
    } catch (e, stackTrace) {
      print('Error al conectar WebSocket: $e');
      print('StackTrace: $stackTrace');
      _isConnecting = false;
      _handleDisconnect();
    }
  }

  /// Envía la suscripción a la estación
  void _sendSubscription() {
    if (_channel == null) {
      print('WARNING: No hay channel para enviar suscripción');
      return;
    }

    try {
      // Formato correcto según documentación de AzuraCast
      final subscription = {
        'subs': {'station:$_stationId': {}}
      };

      _channel!.sink.add(json.encode(subscription));
      print('Suscripción enviada: $subscription');
    } catch (e) {
      print('ERROR al enviar suscripción: $e');
      _handleDisconnect();
    }
  }

  /// Maneja los mensajes recibidos del WebSocket
  void _handleMessage(dynamic message) {
    try {
      // Ignorar pings vacíos
      if (message == '{}') return;

      final data = json.decode(message);

      // Manejo del mensaje de conexión inicial
      if (data.containsKey('connect')) {
        _handleConnectMessage(data['connect']);
      }
      // Manejo de publicaciones (actualizaciones)
      else if (data.containsKey('pub')) {
        _handlePublicationMessage(data['pub']);
      }
    } catch (e) {
      print('Error al procesar mensaje WebSocket: $e');
    }
  }

  /// Maneja el mensaje de conexión inicial
  void _handleConnectMessage(Map<String, dynamic> connectData) {
    print('Mensaje de conexión recibido');

    // Manejar datos legacy SSE
    if (connectData.containsKey('data')) {
      final List<dynamic> dataList = connectData['data'];
      for (var item in dataList) {
        _handleSseData(item);
      }
    }

    // Manejar nuevas publicaciones de Centrifugo
    if (connectData.containsKey('subs')) {
      final subs = connectData['subs'] as Map<String, dynamic>;
      for (var subName in subs.keys) {
        final sub = subs[subName] as Map<String, dynamic>;
        if (sub.containsKey('publications')) {
          final List<dynamic> publications = sub['publications'];
          for (var pub in publications) {
            _handleSseData(pub);
          }
        }
      }
    }
  }

  /// Maneja el mensaje de publicación (actualización en tiempo real)
  void _handlePublicationMessage(Map<String, dynamic> pubData) {
    _handleSseData(pubData);
  }

  /// Procesa los datos SSE y extrae la información de la canción
  void _handleSseData(Map<String, dynamic> ssePayload) {
    try {
      print('Payload recibido: ${json.encode(ssePayload)}');

      if (!ssePayload.containsKey('data')) {
        print('Payload no contiene "data"');
        return;
      }

      final data = ssePayload['data'];
      if (data is! Map<String, dynamic>) {
        print('data no es un Map');
        return;
      }

      // Extraer datos de nowplaying
      if (!data.containsKey('np')) {
        print('data no contiene "np"');
        return;
      }

      final np = data['np'];
      if (np is! Map<String, dynamic>) {
        print('np no es un Map');
        return;
      }

      print('Datos np: ${json.encode(np)}');

      // Extraer información de now_playing
      if (!np.containsKey('now_playing')) {
        print('np no contiene "now_playing"');
        return;
      }

      final nowPlaying = np['now_playing'];
      if (nowPlaying is! Map<String, dynamic>) {
        print('now_playing no es un Map');
        return;
      }

      // Extraer song
      if (!nowPlaying.containsKey('song')) {
        print('now_playing no contiene "song"');
        return;
      }

      final songData = nowPlaying['song'];
      if (songData is! Map<String, dynamic>) {
        print('song no es un Map');
        return;
      }

      // Crear objeto Song
      final song = Song(
        id: songData['id']?.toString() ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: songData['title'] ?? songData['text'] ?? 'Studio94 Radio',
        artist: songData['artist']?.toString().replaceAll('Now On Air: ', '') ??
            'En Vivo',
        albumArt: songData['art'],
        playedAt: nowPlaying.containsKey('played_at') &&
                nowPlaying['played_at'] != null
            ? DateTime.fromMillisecondsSinceEpoch(
                nowPlaying['played_at'] * 1000)
            : DateTime.now(),
      );

      print('Nueva canción recibida: ${song.title} - ${song.artist}');

      // Emitir la actualización solo si el controller está activo
      if (!_songController.isClosed) {
        _songController.add(song);
      } else {
        print('WARNING: Controller está cerrado, no se puede agregar canción');
      }
    } catch (e, stackTrace) {
      print('Error en _handleSseData: $e');
      print('StackTrace: $stackTrace');
    }
  }

  /// Maneja la desconexión
  void _handleDisconnect() {
    _isConnected = false;
    _isConnecting = false;

    // Cancelar la suscripción al stream
    _channelSubscription?.cancel();
    _channelSubscription = null;

    // Programar reconexión automática
    _scheduleReconnect();
  }

  /// Programa una reconexión automática
  void _scheduleReconnect() {
    // No reconectar si el controller está cerrado
    if (_songController.isClosed) {
      print('Controller cerrado, no se programará reconexión');
      return;
    }

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(_reconnectDelay, () {
      print('Intentando reconectar WebSocket...');
      connect();
    });
  }

  /// Cierra solo la conexión WebSocket (sin cerrar el controller)
  Future<void> _closeConnection() async {
    // Primero cancelar la suscripción al stream
    await _channelSubscription?.cancel();
    _channelSubscription = null;

    // Luego cerrar el channel si existe
    if (_channel != null) {
      try {
        // Cerrar el sink si aún está disponible
        await _channel!.sink.close();
      } catch (e) {
        // Ignorar errores al cerrar (puede ya estar cerrado)
        print('Nota: Error al cerrar sink (ignorado): $e');
      }
      _channel = null;
    }

    _isConnected = false;
    _isConnecting = false;
  }

  /// Desconecta del WebSocket y cancela reconexiones
  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    await _closeConnection();
    print('WebSocket desconectado');
  }

  /// Limpia los recursos completamente
  Future<void> dispose() async {
    await disconnect();
    if (!_songController.isClosed) {
      await _songController.close();
    }
  }
}
