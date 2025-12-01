import 'package:jurassic_runner/game/dino_run/style/background_theme.dart';
import '../config/dino_config.dart';

class LevelData {
  final int id;
  final String name;
  final String description;
  final int requiredScore;
  final BackgroundTheme backgroundTheme;
  final double enemySpawnRate;
  final double enemySpeedMultiplier;

  const LevelData({
    required this.id,
    required this.name,
    required this.description,
    required this.requiredScore,
    required this.backgroundTheme,
    this.enemySpawnRate = 2.0,
    this.enemySpeedMultiplier = 1.0,
  });

  static const List<LevelData> allLevels = [
    LevelData(
      id: 1,
      name: 'Forest Run',
      description: 'Begin your journey in the peaceful forest',
      requiredScore: Config.level1RequiredScore,
      backgroundTheme: BackgroundTheme.forest,
      enemySpawnRate: Config.level1SpawnRate,
      enemySpeedMultiplier: Config.level1SpeedMultiplier,
    ),
    LevelData(
      id: 2,
      name: 'Desert Heat',
      description: 'Survive the scorching desert',
      requiredScore: Config.level2RequiredScore,
      backgroundTheme: BackgroundTheme.desert,
      enemySpawnRate: Config.level2SpawnRate,
      enemySpeedMultiplier: Config.level2SpeedMultiplier,
    ),
    LevelData(
      id: 3,
      name: 'Midnight Chase',
      description: 'Run through the dark night',
      requiredScore: Config.level3RequiredScore,
      backgroundTheme: BackgroundTheme.night,
      enemySpawnRate: Config.level3SpawnRate,
      enemySpeedMultiplier: Config.level3SpeedMultiplier,
    ),
    LevelData(
      id: 4,
      name: 'Sunset Sprint',
      description: 'Race against the setting sun',
      requiredScore: Config.level4RequiredScore,
      backgroundTheme: BackgroundTheme.sunset,
      enemySpawnRate: Config.level4SpawnRate,
      enemySpeedMultiplier: Config.level4SpeedMultiplier,
    ),
    LevelData(
      id: 5,
      name: 'Winter Wonderland',
      description: 'Master the icy terrain',
      requiredScore: Config.level5RequiredScore,
      backgroundTheme: BackgroundTheme.winter,
      enemySpawnRate: Config.level5SpawnRate,
      enemySpeedMultiplier: Config.level5SpeedMultiplier,
    ),
    LevelData(
      id: 6,
      name: 'Volcanic Valley',
      description: 'Conquer the fiery volcano',
      requiredScore: 5000,
      backgroundTheme:
          BackgroundTheme.sunset, // Using sunset theme for red/orange
      enemySpawnRate: 1.2,
      enemySpeedMultiplier: 1.8,
    ),
  ];

  static LevelData getLevelById(int id) {
    return allLevels.firstWhere(
      (level) => level.id == id,
      orElse: () => allLevels[0],
    );
  }
}
