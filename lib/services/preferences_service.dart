import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Servicio para gestionar las preferencias del usuario
class PreferencesService {
  static PreferencesService? _instance;
  static SharedPreferences? _preferences;

  PreferencesService._();

  /// Obtiene la instancia singleton del servicio
  static Future<PreferencesService> getInstance() async {
    _instance ??= PreferencesService._();
    _preferences ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  // Getters para obtener valores

  /// Obtiene el volumen guardado (0.0 - 1.0)
  double get volume =>
      _preferences?.getDouble(AppConstants.keyVolume) ??
      AppConstants.defaultVolume;

  /// Obtiene la calidad de streaming seleccionada
  String get streamQuality =>
      _preferences?.getString(AppConstants.keyStreamQuality) ??
      AppConstants.qualityHigh;

  /// Obtiene el idioma seleccionado (es, en)
  String get language =>
      _preferences?.getString(AppConstants.keyLanguage) ?? 'es';

  /// Obtiene el modo de tema (system, light, dark)
  String get themeMode =>
      _preferences?.getString(AppConstants.keyThemeMode) ?? 'dark';

  /// Verifica si las notificaciones están habilitadas
  bool get notificationsEnabled =>
      _preferences?.getBool(AppConstants.keyNotificationsEnabled) ?? true;

  /// Obtiene la lista de favoritos (IDs de canciones)
  List<String> get favorites =>
      _preferences?.getStringList(AppConstants.keyFavorites) ?? [];

  // Setters para guardar valores

  /// Guarda el volumen
  Future<bool> setVolume(double value) async {
    return await _preferences?.setDouble(AppConstants.keyVolume, value) ??
        false;
  }

  /// Guarda la calidad de streaming
  Future<bool> setStreamQuality(String quality) async {
    return await _preferences?.setString(
            AppConstants.keyStreamQuality, quality) ??
        false;
  }

  /// Guarda el idioma
  Future<bool> setLanguage(String language) async {
    return await _preferences?.setString(AppConstants.keyLanguage, language) ??
        false;
  }

  /// Guarda el modo de tema
  Future<bool> setThemeMode(String mode) async {
    return await _preferences?.setString(AppConstants.keyThemeMode, mode) ??
        false;
  }

  /// Guarda el estado de notificaciones
  Future<bool> setNotificationsEnabled(bool enabled) async {
    return await _preferences?.setBool(
            AppConstants.keyNotificationsEnabled, enabled) ??
        false;
  }

  /// Agrega una canción a favoritos
  Future<bool> addFavorite(String songId) async {
    final currentFavorites = favorites;
    if (!currentFavorites.contains(songId)) {
      currentFavorites.add(songId);
      return await _preferences?.setStringList(
              AppConstants.keyFavorites, currentFavorites) ??
          false;
    }
    return true;
  }

  /// Elimina una canción de favoritos
  Future<bool> removeFavorite(String songId) async {
    final currentFavorites = favorites;
    currentFavorites.remove(songId);
    return await _preferences?.setStringList(
            AppConstants.keyFavorites, currentFavorites) ??
        false;
  }

  /// Verifica si una canción está en favoritos
  bool isFavorite(String songId) {
    return favorites.contains(songId);
  }

  /// Limpia todas las preferencias
  Future<bool> clearAll() async {
    return await _preferences?.clear() ?? false;
  }
}
