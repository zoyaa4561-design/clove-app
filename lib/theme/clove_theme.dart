import 'package:flutter/material.dart';

class CloveColors {
  static const Color forestGreen = Color(0xFF344E41);
  static const Color forestDeep = Color(0xFF24372D);
  static const Color sageGreen = Color(0xFFA3B18A);
  static const Color ivory = Color(0xFFF5F0E6);
  static const Color cardCream = Color(0xFFFCFBF7);
  static const Color softBeige = Color(0xFFE9E5D9);
  static const Color borderCream = Color(0xFFE2DAC6);
  static const Color champagneGold = Color(0xFFD6BD8A);
  static const Color charcoal = Color(0xFF28332D);
}

class CloveTheme {
  static ThemeData get light => ThemeData(
        scaffoldBackgroundColor: CloveColors.ivory,
        primaryColor: CloveColors.forestGreen,
        colorScheme: ColorScheme.fromSeed(
          seedColor: CloveColors.forestGreen,
          primary: CloveColors.forestGreen,
          secondary: CloveColors.sageGreen,
          surface: CloveColors.cardCream,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: CloveColors.forestGreen,
          foregroundColor: Color(0xFFFAF9F6),
          elevation: 0,
          centerTitle: false,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: CloveColors.forestGreen,
            foregroundColor: CloveColors.ivory,
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: CloveColors.softBeige),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: CloveColors.softBeige),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: CloveColors.forestGreen, width: 1.5),
          ),
        ),
        useMaterial3: true,
      );
}

String formatRupiah(num amount) {
  final int val = amount.round();
  final String str = val.toString();
  final StringBuffer buf = StringBuffer();
  int count = 0;
  for (int i = str.length - 1; i >= 0; i--) {
    buf.write(str[i]);
    count++;
    if (count % 3 == 0 && i != 0) {
      buf.write('.');
    }
  }
  return 'Rp ${buf.toString().split('').reversed.join()}';
}
