import 'package:flutter/material.dart';

/// Colores de la aplicación Studio94 Radio
class AppColors {
  // Colores principales - Dark Theme
  static const Color primaryDark = Color(0xFF1a1a2e);
  static const Color secondaryDark = Color(0xFF16213e);
  static const Color accentDark = Color(0xFF0f3460);
  static const Color highlightDark = Color(0xFFe94560);

  // Colores principales - Light Theme
  static const Color primaryLight = Color(0xFFFFFFFF); // Blanco puro
  static const Color secondaryLight =
      Color(0xFFFFF0F0); // Blanco con tinte rosado
  static const Color accentLight = Color(0xFFFFE6E6); // Rosa muy claro
  static const Color highlightLight = Color(0xFFe94560); // Rojo principal

  // Colores de texto
  static const Color textPrimaryDark = Color(0xFFffffff);
  static const Color textSecondaryDark = Color(0xFFb0b3b8);
  static const Color textPrimaryLight = Color(0xFF1a1a2e);
  static const Color textSecondaryLight =
      Color(0xFFe94560); // Usando el rojo para textos secundarios

  // Colores de gradiente
  static const List<Color> gradientDark = [
    Color(0xFF1a1a2e),
    Color(0xFF16213e),
    Color(0xFF0f3460),
  ];

  static const List<Color> gradientLight = [
    Color(0xFFFFFFFF), // Blanco puro
    Color(0xFFFFF0F0), // Blanco rosado
    Color(0xFFFFE6E6), // Rosa muy claro
  ];

  // Colores para el ecualizador
  static const Color equalizerPrimary = Color(0xFFe94560);
  static const Color equalizerSecondary = Color(0xFF0f3460);

  // Colores de estado
  static const Color success = Color(0xFF28a745);
  static const Color warning = Color(0xFFffc107);
  static const Color error = Color(0xFFdc3545);
  static const Color info = Color(0xFF17a2b8);
}
