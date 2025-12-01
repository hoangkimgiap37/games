import 'package:flutter/material.dart';

enum BackgroundTheme {
  forest,
  desert,
  night,
  sunset,
  winter,
}

class BackgroundThemeData {
  final String name;
  final ColorFilter? colorFilter;
  final Color skyTint;

  const BackgroundThemeData({
    required this.name,
    this.colorFilter,
    required this.skyTint,
  });

  static const Map<BackgroundTheme, BackgroundThemeData> themes = {
    BackgroundTheme.forest: BackgroundThemeData(
      name: 'Forest',
      colorFilter: null, // Default, no filter
      skyTint: Color(0xFF87CEEB), // Sky blue
    ),
    BackgroundTheme.desert: BackgroundThemeData(
      name: 'Desert',
      colorFilter: ColorFilter.mode(
        Color(0xFFFFD700), // Golden
        BlendMode.modulate,
      ),
      skyTint: Color(0xFFFFE4B5), // Moccasin
    ),
    BackgroundTheme.night: BackgroundThemeData(
      name: 'Night',
      colorFilter: ColorFilter.mode(
        Color(0xFF1A1A3E), // Dark blue
        BlendMode.modulate,
      ),
      skyTint: Color(0xFF0F0F23), // Very dark blue
    ),
    BackgroundTheme.sunset: BackgroundThemeData(
      name: 'Sunset',
      colorFilter: ColorFilter.mode(
        Color(0xFFFF6B6B), // Coral red
        BlendMode.modulate,
      ),
      skyTint: Color(0xFFFF8C42), // Orange
    ),
    BackgroundTheme.winter: BackgroundThemeData(
      name: 'Winter',
      colorFilter: ColorFilter.mode(
        Color(0xFFB0E0E6), // Powder blue
        BlendMode.modulate,
      ),
      skyTint: Color(0xFFE0F7FA), // Light cyan
    ),
  };
}
