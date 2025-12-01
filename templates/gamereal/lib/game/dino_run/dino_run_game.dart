
import 'dart:ui';

import 'package:basic/game/dino_run/components/dino.dart';
import 'package:basic/game/dino_run/widget/hud.dart';
import 'package:basic/game/dino_run/widget/pause_menu.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:flame/text.dart';
import 'package:hive/hive.dart';

import 'components/background.dart';
import 'components/enemy_manager.dart';
import '../common/audio_manager.dart';
import '../common/player_data.dart';
import '../common/settings.dart';
import 'style/assets.dart';
import 'widget/game_over_menu.dart';

class DinoRunGame extends FlameGame with TapDetector, HasCollisionDetection {
  DinoRunGame({super.camera});

  late Dino dino;
  late EnemyManager enemyManager;
  //late TextComponent score;
  late Settings settings;
  late PlayerData playerData;

  static const _imageAssets = [
    DinoAssets.enemyAngryPig,
    DinoAssets.enemyBat,
    DinoAssets.enemyRino,
    DinoAssets.dino,
    DinoAssets.dinoTardSheet
  ];

  static const _audioAssets = [
    DinoAssets.audioHurt7,
    DinoAssets.audioJump14,
    DinoAssets.audioPlatformerLoop,
  ];

  Vector2 get virtualSize => camera.viewport.virtualSize;


  @override
  Future<void> onLoad() async {
    await Flame.device.fullScreen();
    await Flame.device.setLandscape();

    /// Read [PlayerData] and [Settings] from hive.
    playerData = await _readPlayerData();
    settings = await _readSettings();


    /// Initilize [AudioManager].
    await AudioManager.instance.init(_audioAssets, settings);

    // Start playing background music. Internally takes care
    // of checking user settings.
    AudioManager.instance.startBgm(DinoAssets.audioPlatformerLoop);

    await images.loadAll(_imageAssets);

    camera.viewfinder.position = camera.viewport.virtualSize * 0.5;

    camera.backdrop.add(Background());
  }


  void startGamePlay() {
    dino = Dino(images.fromCache(DinoAssets.dinoTardSheet), playerData);
    enemyManager = EnemyManager();

    world.add(dino);
    world.add(enemyManager);
  }


  void _disconnectActors() {
    dino.removeFromParent();
    enemyManager.removeAllEnemies();
    enemyManager.removeFromParent();
  }

  void reset() {
    // First disconnect all actions from game world.
    _disconnectActors();

    // Reset player data to inital values.
    playerData.currentScore = 0;
    playerData.lives = 5;
  }



  @override
  void update(double dt) {
   //score.text = "Score: ${dt}";
    if (playerData.lives <= 0) {
      overlays.add(GameOverMenu.id);
      overlays.remove(Hud.id);
      pauseEngine();
      AudioManager.instance.pauseBgm();
    }
    super.update(dt);
  }


  @override
  void onTap(){
    if (overlays.isActive(Hud.id)) {
      dino.jump();
    }
    super.onTap();

  }


  /// This method reads [PlayerData] from the hive box.
  Future<PlayerData> _readPlayerData() async {
    final playerDataBox =
    await Hive.openBox<PlayerData>('DinoRun.PlayerDataBox');
    final playerData = playerDataBox.get('DinoRun.PlayerData');

    // If data is null, this is probably a fresh launch of the game.
    if (playerData == null) {
      // In such cases store default values in hive.
      await playerDataBox.put('DinoRun.PlayerData', PlayerData());
    }

    // Now it is safe to return the stored value.
    return playerDataBox.get('DinoRun.PlayerData')!;
  }

  /// This method reads [Settings] from the hive box.
  Future<Settings> _readSettings() async {
    final settingsBox = await Hive.openBox<Settings>('DinoRun.SettingsBox');
    final settings = settingsBox.get('DinoRun.Settings');

    // If data is null, this is probably a fresh launch of the game.
    if (settings == null) {
      // In such cases store default values in hive.
      await settingsBox.put(
        'DinoRun.Settings',
        Settings(bgm: true, sfx: true),
      );
    }

    // Now it is safe to return the stored value.
    return settingsBox.get('DinoRun.Settings')!;
  }


  TextComponent buildScore() {
    return TextComponent(
      text: "Score: 0",
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.bold,
          fontFamily: "Game"
        )
      ),
      anchor: Anchor.center,
      position: Vector2(size.x/2,size.y/2 * 0.2)
    );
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
