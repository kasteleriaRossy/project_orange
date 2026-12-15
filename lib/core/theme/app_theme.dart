
import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color orange = Color(0xFFFF7A00);
  static const Color white = Color(0xFFFFFFFF);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: orange,
      brightness: Brightness.light,
    ).copyWith(primary: orange, onPrimary: white, surface: white);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: white,
      appBarTheme: const AppBarTheme(
        backgroundColor: orange,
        foregroundColor: white,
      ),
    );
  }
}