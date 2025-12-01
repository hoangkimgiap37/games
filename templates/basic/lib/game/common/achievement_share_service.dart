import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'achievement.dart';

/// Service for sharing achievements to social media
class AchievementShareService {
  static final AchievementShareService instance = AchievementShareService._();
  AchievementShareService._();

  /// Share an achievement to social media
  Future<void> shareAchievement(Achievement achievement) async {
    final shareText = _generateShareText(achievement);

    try {
      await Share.share(
        shareText,
        subject: 'Dino Run Achievement Unlocked!',
      );
    } catch (e) {
      // Handle share error silently
      debugPrint('Failed to share achievement: $e');
    }
  }

  /// Generate shareable text for an achievement
  String _generateShareText(Achievement achievement) {
    final emoji = _getAchievementEmoji(achievement.type);

    return '''
$emoji Achievement Unlocked in Jurassic Runner! $emoji

${achievement.title}
${achievement.description}

Progress: ${achievement.currentProgress}/${achievement.targetValue}
Reward: ${achievement.coinReward} coins

#JurassicRunner #Achievement #Gaming
''';
  }

  /// Get emoji based on achievement type
  String _getAchievementEmoji(AchievementType type) {
    switch (type) {
      case AchievementType.reachScore:
        return '🏆';
      case AchievementType.collectCoins:
        return '💰';
      case AchievementType.completeLevels:
        return '🎯';
      case AchievementType.usePowerUps:
        return '⚡';
      case AchievementType.playGames:
        return '🎮';
    }
  }

  /// Share high score
  Future<void> shareHighScore(String playerName, int score, int levelId) async {
    final shareText = '''
🎮 New High Score in Jurassic Runner! 🎮

Player: $playerName
Score: $score
Level: $levelId

Can you beat this? 🏆

#JurassicRunner #HighScore #Gaming
''';

    try {
      await Share.share(
        shareText,
        subject: 'Dino Run High Score!',
      );
    } catch (e) {
      debugPrint('Failed to share high score: $e');
    }
  }
}
