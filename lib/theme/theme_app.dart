import 'package:material_ui/material_ui.dart';

/// Couleurs du theme « Violet profond + menthe ».
abstract final class CouleursApp {
  static const Color violet = Color(0xFF5B3FD9);
  static const Color menthe = Color(0xFF00C2A8);
  static const Color fond = Color(0xFFFAF8FF);
  static const Color texte = Color(0xFF1B1B23);
}

/// Schema de couleurs Material 3, clair ou sombre.
ColorScheme schemaCouleurs({Brightness brightness = Brightness.light}) {
  final ColorScheme base = ColorScheme.fromSeed(
    seedColor: CouleursApp.violet,
    brightness: brightness,
  );

  if (brightness == Brightness.dark) {
    return base.copyWith(
      primary: const Color(0xFFCFC1FF),
      onPrimary: const Color(0xFF2A0E7A),
      tertiary: const Color(0xFF4FDCC4),
      onTertiary: const Color(0xFF00332B),
    );
  }

  return base.copyWith(
    primary: CouleursApp.violet,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFE4DDFF),
    onPrimaryContainer: const Color(0xFF1B0459),
    secondary: const Color(0xFF6C5CA8),
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFFE7E0F5),
    onSecondaryContainer: const Color(0xFF241A45),
    tertiary: CouleursApp.menthe,
    onTertiary: Colors.white,
    tertiaryContainer: const Color(0xFFC6F5EC),
    onTertiaryContainer: const Color(0xFF00332B),
    surface: CouleursApp.fond,
    onSurface: CouleursApp.texte,
    outline: const Color(0xFF7B7391),
  );
}

/// Theme complet de l'application.
ThemeData themeApp({Brightness brightness = Brightness.light}) {
  final ColorScheme couleurs = schemaCouleurs(brightness: brightness);
  final bool sombre = brightness == Brightness.dark;

  return ThemeData(
    useMaterial3: true,
    colorScheme: couleurs,
    scaffoldBackgroundColor: couleurs.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: couleurs.primary,
      foregroundColor: couleurs.onPrimary,
      centerTitle: false,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: couleurs.onPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: couleurs.primary,
        foregroundColor: couleurs.onPrimary,
        disabledBackgroundColor: sombre
            ? couleurs.surfaceContainerHighest
            : const Color(0xFFE9E4F0),
        disabledForegroundColor: couleurs.outline,
        minimumSize: const Size(64, 46),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: couleurs.primary,
        side: BorderSide(color: couleurs.primary),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: sombre ? couleurs.surfaceContainerHighest : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: couleurs.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: couleurs.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: couleurs.primary, width: 2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: couleurs.onSurface,
      contentTextStyle: TextStyle(color: couleurs.surface, fontSize: 13),
      actionTextColor: couleurs.tertiary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}
