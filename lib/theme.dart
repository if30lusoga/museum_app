import 'package:flutter/material.dart';

// one place for color and text so every screen looks the same
ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Colors.blueGrey,
  ).copyWith(surface: Colors.white);

  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final text = base.textTheme;

  return base.copyWith(
    scaffoldBackgroundColor: Colors.white,
    // light weights give the airy museum feel
    textTheme: text.copyWith(
      displaySmall: text.displaySmall?.copyWith(
        fontWeight: FontWeight.w200,
        letterSpacing: 1,
      ),
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w300),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w300),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w300,
        color: Colors.black87,
      ),
    ),
    // dark enough to meet contrast on white
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: Colors.blueGrey.shade600,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    ),
  );
}
