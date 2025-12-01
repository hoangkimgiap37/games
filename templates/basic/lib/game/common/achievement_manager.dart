import 'package:flutter/foundation.dart';
import 'achievement.dart';
import 'player_data.dart';

class AchievementManager extends ChangeNotifier {
  final PlayerData playerData;
  final List<Achievement> achievements = [
    Achievement(
      id: 'first_jump',
      title: 'First Jump',
      description: 'Jump for the first time',
      coinReward: 10,
      type: AchievementType.playGames, // Placeholder type
      targetValue: 1,
    ),
    Achievement(
      id: 'coin_collector_1',
      title: 'Coin Collector I',
      description: 'Collect 100 coins',
      coinReward: 50,
      type: AchievementType.collectCoins,
      targetValue: 100,
    ),
    Achievement(
      id: 'high_scorer_1',
      title: 'High Scorer I',
      description: 'Reach 1000 score',
      coinReward: 100,
      type: AchievementType.reachScore,
      targetValue: 1000,
    ),
    Achievement(
      id: 'power_user',
      title: 'Power User',
      description: 'Use 5 power-ups',
      coinReward: 50,
      type: AchievementType.usePowerUps,
      targetValue: 5,
    ),
  ];

  AchievementManager(this.playerData);

  void updateProgress(AchievementType type, int amount) {
    bool changed = false;
    for (var achievement in achievements) {
      if (achievement.type == type && !achievement.isCompleted) {
        if (type == AchievementType.reachScore) {
          // For reachScore, amount is the current score, we check if it exceeds target
          if (amount >= achievement.targetValue) {
            achievement.currentProgress = achievement.targetValue;
            achievement.isCompleted = true;
            debugPrint('Achievement Unlocked: ${achievement.title}');
            changed = true;
          } else if (amount > achievement.currentProgress) {
            achievement.currentProgress = amount;
            changed = true;
          }
        } else {
          // For others, it's cumulative
          achievement.currentProgress += amount;
          if (achievement.currentProgress >= achievement.targetValue) {
            achievement.currentProgress = achievement.targetValue;
            achievement.isCompleted = true;
            // Notify user via UI overlay (to be implemented)
            debugPrint('Achievement Unlocked: ${achievement.title}');
          }
          changed = true;
        }
      }
    }
    if (changed) notifyListeners();
  }

  void claimReward(String achievementId) {
    final achievement = achievements.firstWhere((a) => a.id == achievementId);
    if (achievement.isCompleted && !achievement.isClaimed) {
      achievement.isClaimed = true;
      playerData.addCoins(achievement.coinReward);
      notifyListeners();
    }
  }
}
