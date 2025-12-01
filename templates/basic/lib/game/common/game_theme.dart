import 'package:flutter/material.dart';

/// Theme configuration for the game
/// This allows easy rebranding by swapping assets and colors
class GameTheme {
  final String id;
  final String displayName;

  // Character
  final String characterSpriteSheet;

  // Backgrounds per level
  final Map<int, String> levelBackgrounds;

  // Collectibles
  final String coinSprite;
  final String powerUpShield;
  final String powerUpSpeed;
  final String powerUpMagnet;
  final String powerUpDoubleJump;

  // UI Colors
  final Color primaryColor;
  final Color accentColor;
  final Color backgroundColor;

  // Sounds
  final String jumpSound;
  final String coinSound;
  final String powerUpSound;
  final String hitSound;
  final String levelCompleteSound;
  final Map<int, String> backgroundMusic;

  const GameTheme({
    required this.id,
    required this.displayName,
    required this.characterSpriteSheet,
    required this.levelBackgrounds,
    required this.coinSprite,
    required this.powerUpShield,
    required this.powerUpSpeed,
    required this.powerUpMagnet,
    required this.powerUpDoubleJump,
    required this.primaryColor,
    required this.accentColor,
    required this.backgroundColor,
    required this.jumpSound,
    required this.coinSound,
    required this.powerUpSound,
    required this.hitSound,
    required this.levelCompleteSound,
    required this.backgroundMusic,
  });
}

/// Current Dino theme configuration
final dinoTheme = GameTheme(
  id: 'dino',
  displayName: 'Dino Run',

  // Character (using existing assets)
  characterSpriteSheet: 'DinoSprites - tard.png',

  // Backgrounds (using existing)
  levelBackgrounds: {
    1: 'Plx1.png', // Forest
    2: 'Plx2.png', // Desert
    3: 'Plx3.png', // Night
    4: 'Plx4.png', // Sunset
    5: 'Plx5.png', // Winter
  },

  // Collectibles (will create simple colored circles for now)
  coinSprite: 'coin.png', // Will create
  powerUpShield: 'powerup_shield.png',
  powerUpSpeed: 'powerup_speed.png',
  powerUpMagnet: 'powerup_magnet.png',
  powerUpDoubleJump: 'powerup_double_jump.png',

  // Colors
  primaryColor: Color(0xFF4CAF50), // Green
  accentColor: Color(0xFFFF9800), // Orange
  backgroundColor: Color(0xFF212121), // Dark

  // Sounds (using existing)
  // Sounds (using existing)
  jumpSound: 'pixel/jump.wav',
  coinSound: 'pixel/collect_fruit.wav',
  powerUpSound: 'pixel/collect_fruit.wav',
  hitSound: 'pixel/hit.wav',
  levelCompleteSound: 'pixel/collect_fruit.wav',
  backgroundMusic: {
    1: 'music/Mr_Smith-Azul.mp3',
    2: 'music/Mr_Smith-Sonorus.mp3',
    3: 'music/Mr_Smith-Sunday_Solitude.mp3',
    4: 'music/Mr_Smith-Azul.mp3',
    5: 'music/Mr_Smith-Sonorus.mp3',
  },
);

/// Active theme (can be changed for rebranding)
GameTheme get activeTheme => dinoTheme;
