# Audio en Segundo Plano - Studio94 Radio

## Cambios Implementados

### 1. Nuevo Handler de Audio en Segundo Plano
**Archivo:** `lib/services/background_audio_handler.dart`

Este archivo maneja la reproducción de audio en segundo plano usando el paquete `audio_service`. Incluye:
- Reproducción continua cuando la app está minimizada
- Controles en la notificación (Play/Pause/Stop)
- Actualización de metadata (título, artista, portada)
- Integración con controles del sistema (centro de control iOS, notificación Android)

### 2. Servicio de Audio Actualizado
**Archivo:** `lib/services/audio_service.dart`

El servicio principal ahora usa `AudioService.init()` para:
- Mantener la reproducción activa en segundo plano
- Mostrar notificación persistente con controles
- Actualizar automáticamente la información de la canción en la notificación

### 3. Permisos iOS
**Archivo:** `ios/Runner/Info.plist`

Agregados:
```xml
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
</array>
```

Esto permite que iOS mantenga el audio activo cuando la app está en segundo plano.

### 4. Permisos Android
**Archivo:** `android/app/src/main/AndroidManifest.xml`

Agregados:
- `FOREGROUND_SERVICE` - Permite servicios en primer plano
- `FOREGROUND_SERVICE_MEDIA_PLAYBACK` - Específico para reproducción de medios
- `WAKE_LOCK` - Mantiene el dispositivo activo durante la reproducción
- Servicio de AudioService configurado
- Receptor de botones multimedia

## Funcionalidades

### En iOS
✅ Música continúa al bloquear la pantalla
✅ Controles en el Centro de Control
✅ Información de la canción en la pantalla de bloqueo
✅ Controles en los AirPods/auriculares

### En Android
✅ Música continúa al minimizar la app
✅ Notificación persistente con controles Play/Pause/Stop
✅ Información de la canción en la notificación
✅ Controles en los auriculares Bluetooth

## Cómo Funciona

### Flujo de Reproducción

1. **Inicio de reproducción**
   - El usuario presiona Play
   - `AudioPlayerService.play()` se llama
   - `BackgroundAudioHandler` inicia el stream
   - Se crea la notificación/control del sistema

2. **App en segundo plano**
   - El audio continúa reproduciéndose
   - La notificación se mantiene visible
   - Los controles siguen funcionando

3. **Actualización de metadata**
   - Cuando cambia la canción
   - `updateCurrentSong()` se llama
   - La notificación se actualiza automáticamente con la nueva información

### Personalización

#### Cambiar el icono de la notificación (Android)
En `lib/services/audio_service.dart`:
```dart
androidNotificationIcon: 'mipmap/ic_launcher', // Cambiar aquí
```

#### Modificar controles de la notificación
En `lib/services/background_audio_handler.dart`:
```dart
playbackState.add(PlaybackState(
  controls: [
    MediaControl.play,    // Agregar o quitar controles
    MediaControl.pause,
    MediaControl.stop,
  ],
  // ...
));
```

## Pruebas

### iOS
1. Ejecutar la app
2. Reproducir música
3. Bloquear la pantalla → La música debe continuar
4. Deslizar hacia arriba para ver Centro de Control → Deben aparecer los controles
5. Usar los controles → Deben funcionar

### Android
1. Ejecutar la app
2. Reproducir música
3. Minimizar la app → La música debe continuar
4. Deslizar hacia abajo → Debe aparecer la notificación con controles
5. Presionar Play/Pause en la notificación → Debe funcionar

## Solución de Problemas

### La música se detiene al minimizar (iOS)
- Verificar que `UIBackgroundModes` esté en Info.plist
- Compilar con `flutter clean && flutter run`

### La notificación no aparece (Android)
- Verificar permisos en AndroidManifest.xml
- Asegurarse de que el servicio AudioService esté declarado
- Compilar completamente: `flutter clean && flutter run`

### Los controles no responden
- Verificar que `BackgroundAudioHandler` esté implementando correctamente play/pause/stop
- Revisar logs con `flutter logs`

## Notas Importantes

1. **Primera ejecución**: Puede tardar más en cargar debido a la inicialización de `audio_service`

2. **Batería**: El audio en segundo plano consume batería. El temporizador de apagado automático ayuda con esto.

3. **Datos móviles**: El streaming continuo consume datos. Asegúrate de advertir a los usuarios.

4. **Metadata**: La información de la canción se actualiza cada 10 segundos (configurable en `app_constants.dart`)

## Próximas Mejoras Opcionales

- [ ] Agregar botón "Next" para saltar canciones (si aplica)
- [ ] Implementar historial de reproducción
- [ ] Agregar ecualizador visual en la notificación
- [ ] Soporte para Chromecast/AirPlay
- [ ] Estadísticas de escucha (tiempo total, canciones favoritas)

---

**Desarrollado para Studio94 Radio**
