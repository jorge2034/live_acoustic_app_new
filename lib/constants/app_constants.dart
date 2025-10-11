/// Constantes de la aplicación Studio94 Radio
library;

class AppConstants {
  // Información de la app
  static const String appName = 'Studio94';
  static const String appVersion = '1.0.0';

  // URLs de streaming (Aquí debes poner la URL real de Studio94)
  static const String streamUrlHigh =
      'https://radiostreambo.live:8010/radio.mp3'; // Calidad alta
  static const String streamUrlMedium =
      'https://radiostreambo.live:8010/radio.mp3'; // Calidad media
  static const String streamUrlLow =
      'https://radiostreambo.live:8010/radio.mp3'; // Calidad baja

  // URL de la API para obtener metadata de canciones
  static const String metadataApiUrl =
      'https://radiostreambo.live/api/nowplaying/studio94';
  static const String programsApiUrl = 'https://api.studio94.com/programs';
  static const String newsApiUrl = 'https://api.studio94.com/news';

  // Redes sociales
  static const String websiteUrl = 'https://www.studio94.com.bo/';
  static const String facebookUrl =
      'https://www.facebook.com/STUDIO94FMBOLIVIA/';
  static const String instagramUrl = 'https://instagram.com/studio94';
  static const String twitterUrl = 'https://twitter.com/studio94';
  static const String whatsappNumber = '+1234567890';

  // Configuración de audio
  static const double defaultVolume = 0.8;
  static const Duration metadataUpdateInterval = Duration(seconds: 10);

  // Configuración de notificaciones
  static const String notificationChannelId = 'studio94_radio_channel';
  static const String notificationChannelName = 'Studio94 Radio';
  static const String notificationChannelDescription =
      'Control de reproducción de Studio94 Radio';

  // Shared Preferences Keys
  static const String keyVolume = 'volume';
  static const String keyStreamQuality = 'stream_quality';
  static const String keyLanguage = 'language';
  static const String keyThemeMode = 'theme_mode';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyFavorites = 'favorites';

  // Valores de calidad de streaming
  static const String qualityHigh = 'high';
  static const String qualityMedium = 'medium';
  static const String qualityLow = 'low';

  // Temporizador - opciones en minutos
  static const List<int> timerOptions = [5, 10, 15, 30, 45, 60, 90, 120];
}
