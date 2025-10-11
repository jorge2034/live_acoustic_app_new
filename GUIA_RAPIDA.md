# Guía Rápida - Studio94 Radio App

## Inicio Rápido

### 1. Instalar Dependencias
```bash
flutter pub get
```

### 2. Configurar URLs (IMPORTANTE)
Editar `lib/constants/app_constants.dart`:
```dart
static const String streamUrlHigh = 'TU_URL_STREAM_ALTA';
static const String streamUrlMedium = 'TU_URL_STREAM_MEDIA';
static const String streamUrlLow = 'TU_URL_STREAM_BAJA';
```

### 3. Ejecutar la App
```bash
flutter run
```

### 4. Compilar para Producción
```bash
# Android APK
flutter build apk --release

# Android Bundle (Play Store)
flutter build appbundle --release

# iOS
flutter build ios --release
```

## Estructura de Archivos Importante

### Configuración
- `lib/constants/app_constants.dart` - URLs de streaming y configuración general
- `lib/constants/app_colors.dart` - Paleta de colores de la app

### Servicios
- `lib/services/audio_service.dart` - Gestión del reproductor de audio
- `lib/services/api_service.dart` - Conexión con APIs (metadata, programas, noticias)
- `lib/services/preferences_service.dart` - Almacenamiento local

### Pantallas
- `lib/screens/home_screen.dart` - Reproductor principal
- `lib/screens/programs_screen.dart` - Programación de la radio
- `lib/screens/news_screen.dart` - Noticias y novedades
- `lib/screens/settings_screen.dart` - Configuración

## Funcionalidades Implementadas

✅ Reproductor de audio streaming
✅ Control de volumen
✅ Temporizador de apagado automático
✅ Sistema de favoritos
✅ Selector de calidad (Alta/Media/Baja)
✅ Tema claro/oscuro automático
✅ Multiidioma (ES/EN)
✅ Compartir canciones
✅ Sección de programación
✅ Sección de noticias
✅ Animación de ecualizador
✅ Diseño responsive

## Comandos Útiles

```bash
# Limpiar proyecto
flutter clean

# Actualizar dependencias
flutter pub upgrade

# Analizar código
flutter analyze

# Ejecutar tests
flutter test

# Ver dispositivos disponibles
flutter devices

# Ejecutar en dispositivo específico
flutter run -d <device-id>
```

## Personalización

### Cambiar Colores
Edita `lib/constants/app_colors.dart`:
```dart
static const Color highlightDark = Color(0xFFe94560); // Color principal
```

### Cambiar Logo
Coloca tu logo en:
- `assets/images/logo.png` (Splash screen)
- `assets/icons/app_icon.png` (Icono de app)

Luego ejecuta:
```bash
flutter pub run flutter_launcher_icons
flutter pub run flutter_native_splash:create
```

### Modificar Opciones de Temporizador
Edita `lib/constants/app_constants.dart`:
```dart
static const List<int> timerOptions = [5, 10, 15, 30, 45, 60, 90, 120];
```

## APIs

La app funciona CON o SIN APIs. Si no tienes APIs configuradas, usará datos de ejemplo.

### Estructura de APIs esperada:

**Canción actual:**
```json
GET /nowplaying
{
  "id": "1",
  "title": "Canción",
  "artist": "Artista",
  "album_art": "url",
  "played_at": "2024-01-01T12:00:00Z"
}
```

**Programas:**
```json
GET /programs
[{
  "id": "1",
  "name": "Programa",
  "host": "DJ Name",
  "day_of_week": "Lunes",
  "start_time": "06:00",
  "end_time": "10:00"
}]
```

**Noticias:**
```json
GET /news
[{
  "id": "1",
  "title": "Título",
  "content": "Contenido",
  "published_at": "2024-01-01T12:00:00Z"
}]
```

## Solución de Problemas Comunes

### No se escucha el audio
1. Verificar URL de streaming en `app_constants.dart`
2. Comprobar conexión a internet
3. Revisar permisos en AndroidManifest.xml

### Error al compilar
```bash
flutter clean
flutter pub get
flutter build apk
```

### Error de versión de Dart
El proyecto requiere Dart >= 3.0.0

## Próximos Pasos Sugeridos

1. Configurar tus URLs de streaming reales
2. Agregar tu logo y colores corporativos
3. Configurar APIs si las tienes
4. Probar en dispositivo real
5. Firmar la app para producción
6. Publicar en Play Store y App Store

## Recursos

- [Flutter Docs](https://flutter.dev/docs)
- [just_audio Package](https://pub.dev/packages/just_audio)
- [Provider Package](https://pub.dev/packages/provider)

---

**Desarrollado para Studio94 Radio**
