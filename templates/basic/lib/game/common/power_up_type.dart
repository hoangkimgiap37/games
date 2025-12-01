import 'package:flutter/material.dart';

enum PowerUpType {
  shield,
  speedBoost,
  magnet,
  doubleJump,
}

class PowerUpConfig {
  final PowerUpType type;
  final String name;
  final Duration duration;
  final Color color;
  final IconData icon;

  const PowerUpConfig({
    required this.type,
    required this.name,
    required this.duration,
    required this.color,
    required this.icon,
  });

  static const Map<PowerUpType, PowerUpConfig> configs = {
    PowerUpType.shield: PowerUpConfig(
      type: PowerUpType.shield,
      name: 'Shield',
      duration: Duration(seconds: 5),
      color: Color(0xFF2196F3), // Blue
      icon: Icons.shield,
    ),
    PowerUpType.speedBoost: PowerUpConfig(
      type: PowerUpType.speedBoost,
      name: 'Speed Boost',
      duration: Duration(seconds: 5),
      color: Color(0xFFFF5722), // Deep Orange
      icon: Icons.flash_on,
    ),
    PowerUpType.magnet: PowerUpConfig(
      type: PowerUpType.magnet,
      name: 'Magnet',
      duration: Duration(seconds: 10),
      color: Color(0xFF9C27B0), // Purple
      icon: Icons.attractions,
    ),
    PowerUpType.doubleJump: PowerUpConfig(
      type: PowerUpType.doubleJump,
      name: 'Double Jump',
      duration: Duration(seconds: 10),
      color: Color(0xFF4CAF50), // Green
      icon: Icons.arrow_upward,
    ),
  };

  static PowerUpConfig get(PowerUpType type) => configs[type]!;
}
