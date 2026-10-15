import 'package:flutter/material.dart';

/// Colour palettes for the three acts of the game:
/// playful (levels) → mysterious (reward) → elegant (finale).
abstract final class Palette {
  // Act 1 — playful arcade.
  static const sky = Color(0xFF2B2D72);
  static const grape = Color(0xFF6A3FD8);
  static const bubblegum = Color(0xFFFF5FA2);
  static const lemon = Color(0xFFFFD84D);
  static const mint = Color(0xFF3EE6B8);
  static const tangerine = Color(0xFFFF8A3D);
  static const ink = Color(0xFF1B1446);
  static const cream = Color(0xFFFFF8EC);

  // Act 2 — suspicious.
  static const dusk = Color(0xFF241B3A);
  static const dusk2 = Color(0xFF3B2756);

  // Act 3 — elegant finale.
  static const night = Color(0xFF0B0A12);
  static const night2 = Color(0xFF1A1220);
  static const rose = Color(0xFFE8A0BF);
  static const blush = Color(0xFFF6D5DC);
  static const gold = Color(0xFFE9C46A);
  static const pearl = Color(0xFFF7F1EA);
}

abstract final class Fonts {
  static const playful = 'Fredoka';
  static const elegant = 'PlayfairDisplay';
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: Fonts.playful,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Palette.grape,
      brightness: Brightness.dark,
      primary: Palette.lemon,
      secondary: Palette.bubblegum,
      surface: Palette.ink,
    ),
    scaffoldBackgroundColor: Palette.sky,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Palette.cream,
      displayColor: Palette.cream,
      fontFamily: Fonts.playful,
    ),
    splashFactory: InkSparkle.splashFactory,
  );
}

/// Gentle-motion helper: honours the OS "reduce motion" setting.
extension MotionContext on BuildContext {
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;

  Duration motion(Duration normal) => reduceMotion
      ? Duration(milliseconds: normal.inMilliseconds ~/ 4)
      : normal;
}
