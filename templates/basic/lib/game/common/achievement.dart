enum AchievementType {
  collectCoins,
  reachScore,
  playGames,
  usePowerUps,
  completeLevels,
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final int coinReward;
  final AchievementType type;
  final int targetValue;

  int currentProgress = 0;
  bool isCompleted = false;
  bool isClaimed = false;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.coinReward,
    required this.type,
    required this.targetValue,
  });

  double get progressRatio => (currentProgress / targetValue).clamp(0.0, 1.0);
}
