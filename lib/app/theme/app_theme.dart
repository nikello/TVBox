import 'package:material_ui/material_ui.dart';

/// TV-first dark theme and visual focus tokens for 10-foot UI, Desktop, and Mobile.
abstract final class AppTheme {
  static const Color backgroundDark = Color(0xFF0B1120);
  static const Color surfaceDark = Color(0xFF131C31);
  static const Color surfaceContainerDark = Color(0xFF1C2742);
  static const Color accentCyan = Color(0xFF38BDF8);
  static const Color accentIndigo = Color(0xFF818CF8);
  static const Color focusBorderColor = Color(0xFF38BDF8);

  static ThemeData dark() {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: accentCyan,
          brightness: Brightness.dark,
          surface: surfaceDark,
        ).copyWith(
          primary: accentCyan,
          secondary: accentIndigo,
          surface: surfaceDark,
          surfaceContainerHighest: surfaceContainerDark,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: backgroundDark,
      cardTheme: CardThemeData(
        color: surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: const Color(0xFF0F172A),
        indicatorColor: accentCyan.withValues(alpha: 0.2),
        selectedIconTheme: const IconThemeData(color: accentCyan, size: 26),
        unselectedIconTheme: IconThemeData(
          color: Colors.white.withValues(alpha: 0.68),
          size: 24,
        ),
        selectedLabelTextStyle: const TextStyle(
          color: accentCyan,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: Colors.white.withValues(alpha: 0.72),
          fontSize: 14,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0F172A),
        indicatorColor: accentCyan.withValues(alpha: 0.2),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainerDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: focusBorderColor, width: 2.5),
        ),
      ),
    );
  }
}
