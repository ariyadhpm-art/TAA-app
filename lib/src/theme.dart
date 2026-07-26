import 'package:flutter/material.dart';

// Same token family as ta-web/src/styles.css
const paper = Color(0xFFFAF8F4);
const ink = Color(0xFF1A2E35);
const taGreen = Color(0xFF0E7C66);
const taGreenSoft = Color(0xFFE3F1ED);
const amber = Color(0xFFC77D1E);
const amberSoft = Color(0xFFF8EDDC);
const line = Color(0xFFE4DED2);

final taTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: paper,
  colorScheme: ColorScheme.fromSeed(seedColor: taGreen, surface: paper),
  fontFamily: 'IBMPlexSansArabic', // bundle via assets in build slice
  appBarTheme: const AppBarTheme(
    backgroundColor: paper, foregroundColor: ink, elevation: 0),
  cardTheme: CardTheme(
    color: Colors.white, elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: const BorderSide(color: line)),
  ),
);
