/// Game configuration constants
/// Adjust these values to change game difficulty and progression
class Config {
  // Original dino physics settings
  static const gameSpeed = 200.0;
  static const groundHeight = 32.0;
  static const dinoTopBottomSpacing = 10.0;
  static const numberOfTileAlongWidth = 10.0;
  static const pipeInterval = 1.5;
  static const birthVelocity = 210;
  static const gravity = 800.0;

  // Level unlock requirements (score needed to unlock next level)
  static const int level1RequiredScore = 10; // Reduced from 50
  static const int level2RequiredScore = 20; // Reduced from 100
  static const int level3RequiredScore = 30; // Reduced from 150
  static const int level4RequiredScore = 40; // Reduced from 200
  static const int level5RequiredScore = 50; // Reduced from 250

  // Enemy spawn rates (seconds between spawns)
  static const double level1SpawnRate = 2.5;
  static const double level2SpawnRate = 2.0;
  static const double level3SpawnRate = 1.8;
  static const double level4SpawnRate = 1.5;
  static const double level5SpawnRate = 1.2;

  // Enemy speed multipliers
  static const double level1SpeedMultiplier = 1.0;
  static const double level2SpeedMultiplier = 1.2;
  static const double level3SpeedMultiplier = 1.4;
  static const double level4SpeedMultiplier = 1.6;
  static const double level5SpeedMultiplier = 1.8;

  // Player settings
  static const int initialLives = 5;
  static const double jumpVelocity = -300;

  // Coin spawn settings
  static const double coinSpawnInterval = 1.5; // seconds
  static const double coinSpawnChance = 0.3; // 30% chance
}
