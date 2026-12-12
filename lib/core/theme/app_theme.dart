import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const primary = Color(0xFF0891B2);
  static const lightBlue = Color(0xFFE6F6FA);
  static const darkText = Color(0xFF0F2530);
  static const error = Color(0xFFE5484D);

  static const double spacing = 16.0;
  static const double smallSpacing = 8.0;
  static const double radius = 12.0;

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      error: error,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFF8FAFC),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: darkText,
      elevation: 0,
    ),
  );

  static final dark = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
    ),
  );
}
