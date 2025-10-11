# Studio94 Radio - Aplicación Móvil

Aplicación móvil completa para la radio online **Studio94**, desarrollada en Flutter con soporte para Android e iOS.

## Características

### Reproductor de Audio
- ✅ Reproducción en vivo del stream de radio
- ✅ Controles Play/Pause/Stop
- ✅ Control de volumen con slider
- ✅ Temporizador de apagado automático (5, 10, 15, 30, 45, 60, 90, 120 minutos)
- ✅ Selección de calidad de streaming (Alta, Media, Baja)
- ✅ Reproducción en segundo plano

### Información de Canciones
- ✅ Muestra portada del tema actual
- ✅ Nombre de la canción y artista
- ✅ Actualización automática de metadata cada 10 segundos
- ✅ Sistema de favoritos

### Interfaz
- ✅ Diseño moderno y minimalista
- ✅ Animación de ecualizador visual cuando la música está sonando
- ✅ Tema claro y oscuro (automático, manual)
- ✅ Gradientes y efectos visuales

### Funcionalidades Adicionales
- ✅ Programación de la radio con horarios
- ✅ Sección de noticias y novedades musicales
- ✅ Sistema de favoritos para canciones
- ✅ Compartir canciones en redes sociales
- ✅ Soporte multiidioma (Español/Inglés)
- ✅ Configuración de notificaciones
- ✅ Links a redes sociales

## Arquitectura del Proyecto

```
lib/
├── constants/          # Constantes de la app (colores, URLs, configuración)
│   ├── app_colors.dart
│   └── app_constants.dart
├── models/            # Modelos de datos
│   ├── song.dart
│   ├── program.dart
│   └── news_item.dart
├── providers/         # Gestión de estado con Provider
│   └── radio_provider.dart
├── screens/           # Pantallas de la aplicación
│   ├── home_screen.dart
│   ├── main_screen.dart
│   ├── news_screen.dart
│   ├── programs_screen.dart
│   └── settings_screen.dart
├── services/          # Servicios (audio, API, preferencias)
│   ├── api_service.dart
│   ├── audio_service.dart
│   └── preferences_service.dart
├── widgets/           # Widgets reutilizables
│   └── equalizer_animation.dart
└── main.dart          # Punto de entrada de la app
```

## Dependencias Principales

- **just_audio** (^0.9.39) - Reproducción de audio streaming
- **audio_service** (^0.18.15) - Servicio de audio en segundo plano
- **provider** (^6.1.2) - Gestión de estado
- **shared_preferences** (^2.2.3) - Almacenamiento local
- **cached_network_image** (^3.3.1) - Caché de imágenes
- **share_plus** (^7.2.2) - Compartir contenido
- **http** (^1.2.1) - Peticiones HTTP
- **url_launcher** (^6.2.6) - Abrir URLs externas

## Instalación y Configuración

### Requisitos Previos

1. **Flutter SDK** (versión 3.9.2 o superior)
   ```bash
   flutter --version
   ```

2. **Android Studio** o **Xcode** (para desarrollo iOS en macOS)

3. **Dispositivo físico o emulador configurado**

### Pasos de Instalación

1. **Clonar o navegar al directorio del proyecto**
   ```bash
   cd studio94
   ```

2. **Instalar dependencias**
   ```bash
   flutter pub get
   ```

3. **Configurar URLs de Streaming**

   Edita el archivo `lib/constants/app_constants.dart` y actualiza las URLs con las de tu radio:

   ```dart
   static const String streamUrlHigh = 'TU_URL_DE_STREAMING_ALTA';
   static const String streamUrlMedium = 'TU_URL_DE_STREAMING_MEDIA';
   static const String streamUrlLow = 'TU_URL_DE_STREAMING_BAJA';

   static const String metadataApiUrl = 'TU_API_DE_METADATA';
   static const String programsApiUrl = 'TU_API_DE_PROGRAMAS';
   static const String newsApiUrl = 'TU_API_DE_NOTICIAS';
   ```

4. **Agregar imágenes (opcional)**

   Coloca tus imágenes en las siguientes carpetas:
   - `assets/images/logo.png` - Logo para splash screen
   - `assets/icons/app_icon.png` - Icono de la aplicación

5. **Generar iconos de la app** (opcional)
   ```bash
   flutter pub run flutter_launcher_icons
   ```

6. **Generar splash screen** (opcional)
   ```bash
   flutter pub run flutter_native_splash:create
   ```

## Compilación

### Android

#### APK de Prueba
```bash
flutter build apk --release
```
El APK se generará en: `build/app/outputs/flutter-apk/app-release.apk`

#### App Bundle para Play Store
```bash
flutter build appbundle --release
```
El bundle se generará en: `build/app/outputs/bundle/release/app-release.aab`

### iOS

```bash
flutter build ios --release
```

Luego abre el proyecto en Xcode:
```bash
open ios/Runner.xcworkspace
```

## Ejecutar en Modo Desarrollo

### Android
```bash
flutter run
```

### iOS (solo en macOS)
```bash
flutter run
```

### Web (no recomendado para esta app)
```bash
flutter run -d chrome
```

## Configuración de Permisos

### Android (`android/app/src/main/AndroidManifest.xml`)

Ya configurado en el proyecto:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
```

### iOS (`ios/Runner/Info.plist`)

Agrega estos permisos si es necesario:
```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
</array>
```

## API Endpoints

La aplicación espera las siguientes estructuras de API:

### Metadata de Canción Actual
**GET** `https://api.studio94.com/nowplaying`

Respuesta:
```json
{
  "id": "1",
  "title": "Nombre de la Canción",
  "artist": "Nombre del Artista",
  "album_art": "https://url-imagen.jpg",
  "album": "Nombre del Álbum",
  "played_at": "2024-01-01T12:00:00Z"
}
```

### Programación
**GET** `https://api.studio94.com/programs`

Respuesta:
```json
[
  {
    "id": "1",
    "name": "Morning Vibes",
    "description": "Comienza tu día con la mejor música",
    "host": "DJ Carlos",
    "day_of_week": "Lunes",
    "start_time": "06:00",
    "end_time": "10:00",
    "tags": ["Música", "Mañana"]
  }
]
```

### Noticias
**GET** `https://api.studio94.com/news`

Respuesta:
```json
[
  {
    "id": "1",
    "title": "Título de la Noticia",
    "content": "Contenido completo...",
    "image_url": "https://url-imagen.jpg",
    "published_at": "2024-01-01T12:00:00Z",
    "category": "Programación",
    "author": "Equipo Studio94"
  }
]
```

**Nota:** Si no tienes APIs configuradas, la app usará datos de ejemplo (dummy data) que están incluidos en el código.

## Optimización

### Reducir Tamaño de la App
```bash
flutter build apk --release --split-per-abi
```

### Ofuscar Código (recomendado para producción)
```bash
flutter build apk --release --obfuscate --split-debug-info=build/app/outputs/symbols
```

## Solución de Problemas

### Error: "Gradle build failed"
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk
```

### Error: "CocoaPods not found" (iOS)
```bash
sudo gem install cocoapods
cd ios
pod install
cd ..
```

### La app no reproduce audio
1. Verifica que las URLs de streaming sean correctas y accesibles
2. Comprueba que el dispositivo tenga conexión a internet
3. Revisa los permisos de internet en el manifest

## Publicación

### Google Play Store

1. Firma la aplicación siguiendo la [guía oficial de Flutter](https://docs.flutter.dev/deployment/android#signing-the-app)
2. Sube el `.aab` a Play Console
3. Completa la información de la tienda

### Apple App Store

1. Configura certificados y perfiles en el Apple Developer Portal
2. Sube el build desde Xcode
3. Completa la información en App Store Connect

## Próximas Mejoras Sugeridas

- [ ] Notificaciones persistentes con controles multimedia
- [ ] Historial de canciones reproducidas
- [ ] Sistema de podcasts
- [ ] Chat en vivo con otros oyentes
- [ ] Estadísticas de escucha
- [ ] Integración con Chromecast/AirPlay
- [ ] Modo offline para podcasts

## Soporte

Para problemas o preguntas:
- Email: support@studio94.com
- Web: https://studio94.com

## Licencia

Copyright © 2024 Studio94 Radio. Todos los derechos reservados.

---

**Desarrollado con ❤️ usando Flutter**
# studio94_app_new
