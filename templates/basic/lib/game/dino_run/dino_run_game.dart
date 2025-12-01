import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:jurassic_runner/game/dino_run/components/dino.dart';
import 'package:jurassic_runner/game/dino_run/widget/hud.dart';
import 'package:jurassic_runner/game/dino_run/widget/pause_menu.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:flame/text.dart';
import 'package:hive/hive.dart';

import 'components/background.dart';
import 'components/enemy_manager.dart';
import 'components/coin_manager.dart';
import 'components/power_up_manager.dart';
import 'components/combo_manager.dart';
import '../common/audio_manager.dart';
import '../common/player_data.dart';
import '../common/leaderboard_service.dart';
import '../../settings/settings.dart';
import '../common/achievement_manager.dart';
import '../common/achievement.dart';
import 'style/assets.dart';
import 'model/level_data.dart';

class DinoRunGame extends FlameGame with TapDetector, HasCollisionDetection {
  final LevelData levelData;
  final AchievementManager achievementManager;
  final SettingsController settings;

  DinoRunGame({
    super.camera,
    required this.levelData,
    required this.achievementManager,
    required this.settings,
  });

  late Dino dino;
  late EnemyManager enemyManager;
  late CoinManager coinManager;
  late PowerUpManager powerUpManager;
  late ComboManager comboManager;
  //late TextComponent score;
  late PlayerData playerData;

  // Track if the level has been completed
  bool levelCompleted = false;

  static const _imageAssets = [
    DinoAssets.enemyAngryPig,
    DinoAssets.enemyBat,
    DinoAssets.enemyRino,
    DinoAssets.dino,
    DinoAssets.dinoTardSheet,
    DinoAssets.dinoDouxSheet,
    DinoAssets.dinoMortSheet,
    DinoAssets.dinoVitaSheet,
    DinoAssets.dinoVietSheet,
  ];

  static const _audioAssets = [
    DinoAssets.audioHurt7,
    DinoAssets.audioJump14,
    DinoAssets.audioPlatformerLoop,
  ];

  Vector2 get virtualSize => camera.viewport.virtualSize;

  double gameSpeed = 1.0;

  @override
  Future<void> onLoad() async {
    await Flame.device.fullScreen();
    await Flame.device.setLandscape();

    /// Read [PlayerData] from hive.
    playerData = await _readPlayerData();
    debugPrint(
        '🎮 [DinoRunGame] PlayerData loaded. totalCoins=${playerData.totalCoins}, highScore=${playerData.highScore}');

    // Reset transient state to ensure fresh start
    playerData.lives = 5;
    playerData.currentScore = 0;
    debugPrint(
        '🎮 [DinoRunGame] Transient state reset. lives=5, currentScore=0, totalCoins=${playerData.totalCoins}');

    /// Initilize [AudioManager].
    await AudioManager.instance.init(_audioAssets, settings);

    // Start playing background music. Internally takes care
    // of checking user settings.
    AudioManager.instance.startBgm(DinoAssets.audioPlatformerLoop);

    await images.loadAll(_imageAssets);

    camera.viewfinder.position = camera.viewport.virtualSize * 0.5;

    camera.backdrop.add(Background(theme: levelData.backgroundTheme));
  }

  void startGamePlay() {
    String dinoSheet = DinoAssets.dinoTardSheet; // Default
    switch (playerData.selectedSkin) {
      case 'doux':
        dinoSheet = DinoAssets.dinoDouxSheet;
        break;
      case 'mort':
        dinoSheet = DinoAssets.dinoMortSheet;
        break;
      case 'vita':
        dinoSheet = DinoAssets.dinoVitaSheet;
        break;
      case 'viet':
        dinoSheet = DinoAssets.dinoVietSheet;
        break;
      case 'tard':
      default:
        dinoSheet = DinoAssets.dinoTardSheet;
        break;
    }

    dino = Dino(images.fromCache(dinoSheet), playerData);
    enemyManager = EnemyManager(
      spawnInterval: levelData.enemySpawnRate,
      speedMultiplier: levelData.enemySpeedMultiplier,
    );
    coinManager = CoinManager();
    powerUpManager = PowerUpManager();
    comboManager = ComboManager();

    world.add(dino);
    world.add(enemyManager);
    world.add(coinManager);
    world.add(powerUpManager);
    add(comboManager); // Add to game directly as it's a HUD element effectively
  }

  void _disconnectActors() {
    dino.removeFromParent();
    enemyManager.removeAllEnemies();
    enemyManager.removeFromParent();
    coinManager.removeFromParent();
    powerUpManager.removeFromParent();
    comboManager.removeFromParent();
  }

  void reset() {
    debugPrint(
        '🔄 [DinoRunGame] Reset called. Before: totalCoins=${playerData.totalCoins}, coinCount=${playerData.coinCount}');
    // First disconnect all actions from game world.
    _disconnectActors();

    // Reset player data to inital values.
    playerData.currentScore = 0;
    playerData.lives = 5;
    playerData.coinCount = 0;
    gameSpeed = 1.0;
    levelCompleted = false;

    debugPrint(
        '🔄 [DinoRunGame] After reset: totalCoins=${playerData.totalCoins}, coinCount=${playerData.coinCount}');

    // Reset managers
    coinManager.reset();
    powerUpManager.reset();
    comboManager.resetCombo();
  }

  @override
  void update(double dt) {
    //score.text = "Score: ${dt}";
    // Check if player completed the level (reached required score)
    // We check this every frame so the level ends immediately when score is reached.
    final hasReachedRequiredScore =
        playerData.currentScore >= levelData.requiredScore;

    if (hasReachedRequiredScore && !levelCompleted) {
      // Level completed successfully!
      levelCompleted = true;
      playerData.completeLevel(levelData.id, playerData.currentScore);

      // Submit score to leaderboard
      LeaderboardService.instance.submitScore(
        playerName: playerData.playerName,
        score: playerData.currentScore,
        levelId: levelData.id,
      );

      overlays.add('LevelCompleteMenu');
      overlays.remove('Hud');
      pauseEngine();
      AudioManager.instance.pauseBgm();
    }

    if (playerData.lives <= 0) {
      if (!hasReachedRequiredScore && !levelCompleted) {
        // Level failed - didn't reach required score and died
        // Still submit score to leaderboard (even if failed)
        LeaderboardService.instance.submitScore(
          playerName: playerData.playerName,
          score: playerData.currentScore,
          levelId: levelData.id,
        );

        overlays.add('GameOverMenu');
        overlays.remove('Hud');
        pauseEngine();
        AudioManager.instance.pauseBgm();
      }

      // Track achievement: High Scorer (check current score)
      achievementManager.updateProgress(
          AchievementType.reachScore, playerData.currentScore);
    }
    super.update(dt);
  }

  @override
  void onTap() {
    if (overlays.isActive(Hud.id)) {
      dino.jump();
    }
    super.onTap();
  }

  /// This method reads [PlayerData] from the hive box.
  Future<PlayerData> _readPlayerData() async {
    debugPrint('📦 [DinoRunGame] Opening Hive box...');
    final playerDataBox =
        await Hive.openBox<PlayerData>('DinoRun.PlayerDataBox');
    final playerData = playerDataBox.get('DinoRun.PlayerData');

    // If data is null, this is probably a fresh launch of the game.
    if (playerData == null) {
      debugPrint(
          '📦 [DinoRunGame] No existing data found. Creating new PlayerData.');
      // In such cases store default values in hive.
      await playerDataBox.put('DinoRun.PlayerData', PlayerData());
    } else {
      debugPrint(
          '📦 [DinoRunGame] Existing data found: totalCoins=${playerData.totalCoins}');
    }

    // Now it is safe to return the stored value.
    final data = playerDataBox.get('DinoRun.PlayerData')!;

    // Migration: 'default' -> 'tard'
    if (data.selectedSkin == 'default') {
      debugPrint('📦 [DinoRunGame] Migrating skin from default to tard');
      data.selectedSkin = 'tard';
      data.save();
    }

    debugPrint(
        '📦 [DinoRunGame] Returning PlayerData: totalCoins=${data.totalCoins}, highScore=${data.highScore}');
    return data;
  }

  TextComponent buildScore() {
    return TextComponent(
        text: "Score: 0",
        textRenderer: TextPaint(
            style: TextStyle(
                fontSize: 40, fontWeight: FontWeight.bold, fontFamily: "Game")),
        anchor: Anchor.center,
        position: Vector2(size.x / 2, size.y / 2 * 0.2));
  }

  @override
  void lifecycleStateChange(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        // On resume, if active overlay is not PauseMenu,
        // resume the engine (lets the parallax effect play).
        if (!(overlays.isActive(PauseMenu.id))
            //&& !(overlays.isActive(GameOverMenu.id))
            ) {
          resumeEngine();
        }
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        // If game is active, then remove Hud and add PauseMenu
        // before pausing the game.
        if (overlays.isActive(Hud.id)) {
          overlays.remove(Hud.id);
          overlays.add(PauseMenu.id);
        }
        pauseEngine();
        break;
    }
    super.lifecycleStateChange(state);
  }
}
