# WebSocket para NowPlaying en Tiempo Real

## Cambios Implementados

Se ha reemplazado el sistema de actualización basado en **Timer** (cada 10 segundos) por **WebSocket** para recibir actualizaciones de la canción actual en **tiempo real**.

### Ventajas del WebSocket

✅ **Actualizaciones instantáneas** - La información de la canción se actualiza en cuanto cambia, sin demoras
✅ **Menor consumo de datos** - Solo se envía información cuando hay cambios
✅ **Menor consumo de batería** - No hay polling constante al servidor
✅ **Conexión persistente** - Mantiene conexión abierta para actualizaciones push
✅ **Reconexión automática** - Si se pierde la conexión, se reconecta automáticamente en 5 segundos

## Archivos Modificados/Creados

### 1. **Nuevo Servicio: `lib/services/websocket_service.dart`**

Servicio que maneja toda la lógica de WebSocket:

```dart
class WebSocketService {
  - Conecta a: wss://radiostreambo.live/api/live/nowplaying/websocket
  - Se suscribe a: station:studio94
  - Parsea mensajes de tipo: connect, pub
  - Emite canciones via Stream<Song>
  - Reconexión automática en caso de desconexión
}
```

### 2. **Modificado: `pubspec.yaml`**

Agregado el paquete:
```yaml
web_socket_channel: ^2.4.0
```

### 3. **Modificado: `lib/providers/radio_provider.dart`**

**Eliminado:**
- `Timer? _metadataTimer` - Ya no se usa polling con timer
- Método `_updateMetadata()` con timer periódico

**Agregado:**
- `WebSocketService _websocketService` - Nueva instancia del servicio
- `StreamSubscription<Song>? _websocketSubscription` - Suscripción al stream de canciones
- Conexión automática al reproducir
- Desconexión automática al pausar/detener

## Flujo de Funcionamiento

### 1. **Al presionar PLAY**

```
Usuario presiona PLAY
    ↓
RadioProvider.play()
    ↓
_startMetadataUpdates()
    ↓
WebSocketService.connect()
    ↓
Conecta a wss://radiostreambo.live/api/live/nowplaying/websocket
    ↓
Envía suscripción: {"subs": {"station:studio94": {"recover": true}}}
    ↓
Servidor envía datos iniciales (mensaje "connect")
    ↓
Escucha actualizaciones en tiempo real (mensajes "pub")
```

### 2. **Cuando cambia la canción**

```
Servidor detecta cambio de canción
    ↓
Envía mensaje WebSocket tipo "pub"
    ↓
WebSocketService._handlePublicationMessage()
    ↓
Parsea datos de now_playing.song
    ↓
Crea objeto Song
    ↓
Emite via _songController.add(song)
    ↓
RadioProvider escucha via _websocketSubscription
    ↓
Actualiza _currentSong
    ↓
Llama _audioService.updateCurrentSong()
    ↓
Actualiza notificación
    ↓
notifyListeners()
    ↓
UI se actualiza automáticamente ✨
```

### 3. **Al presionar PAUSE/STOP**

```
Usuario presiona PAUSE/STOP
    ↓
RadioProvider.pause() / stop()
    ↓
_stopMetadataUpdates()
    ↓
WebSocketService.disconnect()
    ↓
Cierra conexión WebSocket
```

### 4. **Reconexión Automática**

Si se pierde la conexión (por red inestable):

```
Conexión WebSocket se pierde
    ↓
_handleDisconnect()
    ↓
Timer(5 segundos)
    ↓
Intenta reconectar automáticamente
```

## Formato de Mensajes WebSocket

### Mensaje de Conexión Inicial

```json
{
  "connect": {
    "time": 1743186890000,
    "subs": {
      "station:studio94": {
        "publications": [
          {
            "data": {
              "np": {
                "now_playing": {
                  "song": {
                    "id": "123",
                    "title": "HOT N COLD",
                    "artist": "KATY PERRY",
                    "art": "https://radiostreambo.live/api/station/studio94/streamer/2/art-1743186890.jpg"
                  },
                  "played_at": 1743186890
                }
              }
            }
          }
        ]
      }
    }
  }
}
```

### Mensaje de Actualización (Publicación)

```json
{
  "pub": {
    "data": {
      "np": {
        "now_playing": {
          "song": {
            "id": "124",
            "title": "PEPAS",
            "artist": "FARRUKO",
            "art": "https://radiostreambo.live/static/uploads/studio94/album_art.png"
          },
          "played_at": 1743187200
        }
      }
    }
  }
}
```

## Manejo de Errores

### Error de Conexión

```dart
try {
  await _channel!.ready;
  print('WebSocket conectado exitosamente');
} catch (e) {
  print('Error al conectar WebSocket: $e');
  _handleDisconnect(); // Programa reconexión
}
```

### Error en Stream

```dart
_channelSubscription = _channel!.stream.listen(
  _handleMessage,
  onError: (error) {
    print('Error en WebSocket: $error');
    _handleDisconnect(); // Reconectar
  },
  onDone: () {
    print('WebSocket cerrado');
    _handleDisconnect(); // Reconectar
  },
);
```

## Depuración

### Logs Importantes

Al conectar:
```
Conectando a WebSocket: wss://radiostreambo.live/api/live/nowplaying/websocket
WebSocket conectado exitosamente
Suscripción enviada: {subs: {station:studio94: {recover: true}}}
Mensaje de conexión recibido
```

Al recibir canción:
```
Nueva canción recibida: HOT N COLD - KATY PERRY
Canción recibida desde WebSocket: HOT N COLD - KATY PERRY
```

Al desconectar:
```
Desconectando WebSocket
WebSocket desconectado
```

Al reconectar:
```
WebSocket cerrado
Intentando reconectar WebSocket...
```

## Comparación: Timer vs WebSocket

| Característica | Timer (Anterior) | WebSocket (Nuevo) |
|---|---|---|
| **Actualización** | Cada 10 segundos | Instantánea |
| **Latencia** | 0-10 segundos | < 1 segundo |
| **Consumo de datos** | Request cada 10s | Solo al cambiar |
| **Consumo de batería** | Alto (polling) | Bajo (push) |
| **Precisión** | Aproximada | Exacta |
| **Conexión** | Request/Response | Persistente |
| **Reconexión** | Manual | Automática |

## Configuración

### Cambiar tiempo de reconexión

En `lib/services/websocket_service.dart`:

```dart
static const _reconnectDelay = Duration(seconds: 5); // Cambiar aquí
```

### Cambiar estación

En `lib/services/websocket_service.dart`:

```dart
static const _stationId = 'studio94'; // Cambiar aquí
```

## Pruebas

1. **Prueba básica:**
   - Abre la app
   - Presiona PLAY
   - Verifica que aparece la canción actual
   - Espera a que cambie la canción en el servidor
   - Verifica que se actualiza automáticamente

2. **Prueba de reconexión:**
   - Reproduce la radio
   - Activa modo avión
   - Espera 10 segundos
   - Desactiva modo avión
   - Verifica que se reconecta automáticamente

3. **Prueba de pausa/stop:**
   - Reproduce la radio
   - Presiona PAUSE
   - Verifica que se desconecta el WebSocket
   - Presiona PLAY
   - Verifica que se reconecta

## Solución de Problemas

### WebSocket no se conecta

1. Verificar que la URL sea correcta
2. Verificar permisos de red (iOS: Info.plist, Android: AndroidManifest.xml)
3. Verificar firewall/VPN

### No se reciben actualizaciones

1. Verificar logs en consola
2. Verificar que el servidor está enviando mensajes
3. Verificar parseo de JSON

### Reconexión infinita

1. Verificar conectividad a internet
2. Verificar que el servidor WebSocket está disponible
3. Aumentar tiempo de reconexión si es necesario

---

**Desarrollado para Studio94 Radio**
*Actualización en tiempo real con WebSocket*
