import 'package:flutter/material.dart';

/// Thème Teranga Drama — couleurs du drapeau sénégalais,
/// mode sombre typique des apps de streaming.
class TerangaTheme {
  static const green = Color(0xFF16A34A); // vert drapeau
  static const yellow = Color(0xFFFDCB46); // jaune drapeau
  static const red = Color(0xFFE03131); // rouge drapeau
  static const bg = Color(0xFF101820);
  static const surface = Color(0xFF0B1219);
  static const card = Color(0xFF1B2633);
  static const textDim = Color(0xFF9AA7B5);

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: base.colorScheme.copyWith(
        primary: green,
        secondary: yellow,
        error: red,
        surface: card,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: yellow,
        unselectedItemColor: Color(0xFF7B8A99),
        type: BottomNavigationBarType.fixed,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: green,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        selectedColor: yellow,
        backgroundColor: card,
        labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }
}
