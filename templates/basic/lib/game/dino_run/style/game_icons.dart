import 'package:flutter/material.dart';

/// Helper class for game-specific icons and visual assets
class GameIcons {
  // Power-up icons with colors
  static IconData getPowerUpIcon(String powerUpId) {
    switch (powerUpId) {
      case 'shield':
        return Icons.shield;
      case 'speed':
        return Icons.flash_on;
      case 'magnet':
        return Icons.attractions;
      case 'double_jump':
        return Icons.arrow_upward;
      default:
        return Icons.star;
    }
  }

  static Color getPowerUpColor(String powerUpId) {
    switch (powerUpId) {
      case 'shield':
        return const Color(0xFF2196F3); // Blue
      case 'speed':
        return const Color(0xFFFFEB3B); // Yellow
      case 'magnet':
        return const Color(0xFF9C27B0); // Purple
      case 'double_jump':
        return const Color(0xFF4CAF50); // Green
      default:
        return Colors.white;
    }
  }

  // Achievement icons
  static IconData getAchievementIcon(String achievementId) {
    if (achievementId.contains('jump')) {
      return Icons.rocket_launch;
    } else if (achievementId.contains('coin')) {
      return Icons.savings;
    } else if (achievementId.contains('score')) {
      return Icons.military_tech;
    } else if (achievementId.contains('power')) {
      return Icons.bolt;
    }
    return Icons.emoji_events;
  }

  // Skin colors
  static Color getSkinColor(String skinId) {
    switch (skinId) {
      case 'default':
        return const Color(0xFF4CAF50); // Green
      case 'red':
        return const Color(0xFFE53935); // Red
      case 'blue':
        return const Color(0xFF1E88E5); // Blue
      case 'purple':
        return const Color(0xFF8E24AA); // Purple
      case 'gold':
        return const Color(0xFFFFD700); // Gold
      default:
        return const Color(0xFF4CAF50);
    }
  }

  // Level theme colors
  static Color getLevelThemeColor(int levelId) {
    if (levelId <= 3) {
      return const Color(0xFF4CAF50); // Green
    } else if (levelId <= 6) {
      return const Color(0xFFFF9800); // Orange
    } else if (levelId <= 9) {
      return const Color(0xFF9C27B0); // Purple
    } else {
      return const Color(0xFFE53935); // Red
    }
  }

  static LinearGradient getLevelGradient(int levelId) {
    final color = getLevelThemeColor(levelId);
    return LinearGradient(
      colors: [
        color,
        color.withOpacity(0.6),
      ],
    );
  }
}
