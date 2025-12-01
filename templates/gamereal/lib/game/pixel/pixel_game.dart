

import 'package:basic/game/dino_run/widget/hud.dart';
import 'package:basic/game/dino_run/widget/pause_menu.dart';
import 'package:basic/game/pixel/components/jump_button.dart';
import 'package:basic/game/pixel/components/player.dart';
import 'package:basic/game/pixel/levels/level.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:flame/text.dart';
import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';

import '../common/audio_manager.dart';
import '../common/player_data.dart';
import '../common/settings.dart';
import 'style/assets.dart';

class PixelGame extends FlameGame with TapDetector, HasKeyboardHandlerComponents,DragCallbacks, HasCollisionDetection {
  PixelGame();

  @override
  Color backgroundColor() => Color(0xFF211F30);

 // late EnemyManager enemyManager;
  //late TextComponent score;
  late Settings settings;
  //late PlayerData playerData;


  static const _audioAssets = [
    PixelAssets.audioBounce,
    PixelAssets.audioCollectFruit,
    PixelAssets.audioDisappear,
    PixelAssets.audioHit,
    PixelAssets.audioJump,
    PixelAssets.audioPlatformerLoop
  ];

  Vector2 get virtualSize => camera.viewport.virtualSize;
  late CameraComponent cam;
  late JoystickComponent joystick;

  final player = Player(character: "Mask Dude");
  bool showControls = true;
  List<String> levelNames = ["level-01","level-02"];
  int currentLevelIndex = 0;


  @override
  Future<void> onLoad() async {
    await Flame.device.fullScreen();
    await Flame.device.setLandscape();

    /// Read [PlayerData] and [Settings] from hive.
    /*playerData = await _readPlayerData();
*/
    settings = await _readSettings();

    /// Initilize [AudioManager].
    await AudioManager.instance.init(_audioAssets, settings);

    // Start playing background music. Internally takes care
    // of checking user settings.
    AudioManager.instance.startBgm(PixelAssets.audioPlatformerLoop);

    await images.loadAllImages();

    /*
    camera.backdrop.add(Background());*/

    //camera.viewfinder.position = camera.viewport.virtualSize * 0.5;
    loadLevel();

    if(showControls) {
      addJoystic();
      add(JumpButton());
    }
  }

  void loadNextLevel(){
    if(currentLevelIndex < levelNames.length - 1){
      currentLevelIndex++;
      loadLevel();
    }else{
      currentLevelIndex = 0;
      loadLevel();
    }
  }

  void loadLevel() {
    Future.delayed(const Duration(seconds: 1),(){
      Level world = Level(
          levelName: levelNames[currentLevelIndex],
          player: player);
      cam = CameraComponent.withFixedResolution(
        world: world,
        width: 640,
        height: 360,
      );
      cam.viewfinder.anchor = Anchor.topLeft;
      cam.priority = 9;

      addAll([cam,world]);
    });
  }


  void _disconnectActors() {
    //player.removeFromParent();
    //enemyManager.removeAllEnemies();
    //enemyManager.removeFromParent();
  }

  void reset() {
    // First disconnect all actions from game world.
    _disconnectActors();

    // Reset player data to inital values.
   // playerData.currentScore = 0;
   // playerData.lives = 5;
  }



  @override
  void update(double dt) {
   //score.text = "Score: ${dt}";
    //if (playerData.lives <= 0) {
     // overlays.add(GameOverMenu.id);
      //overlays.remove(Hud.id);
      //pauseEngine();
      //AudioManager.instance.pauseBgm();
    //}
    if(showControls) {
      updateJoinstick();
    }
    super.update(dt);
  }


  @override
  void onTap(){
    if (overlays.isActive(Hud.id)) {
      //player.jump();
    }
    super.onTap();

  }

  addJoystic(){
    joystick = JoystickComponent(
      knob: SpriteComponent(sprite: Sprite(images.fromCache(PixelAssets.hudKnob))),
      background: SpriteComponent(sprite: Sprite(images.fromCache(PixelAssets.hudJoystick))),
      margin: EdgeInsets.only(left: 32,bottom: 32),
      priority: 10
    );
    add(joystick);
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
    final settingsBox = await Hive.openBox<Settings>('PixelGame.SettingsBox');
    final settings = settingsBox.get('PixelGame.Settings');

    // If data is null, this is probably a fresh launch of the game.
    if (settings == null) {
      // In such cases store default values in hive.
      await settingsBox.put(
        'PixelGame.Settings',
        Settings(bgm: true, sfx: true),
      );
    }

    // Now it is safe to return the stored value.
    return settingsBox.get('PixelGame.Settings')!;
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

  void updateJoinstick() {
    switch(joystick.direction){
      case JoystickDirection.left:
      case JoystickDirection.upLeft:
      case JoystickDirection.downLeft:
        player.horizontalMovement = -1;
        //player.playerDirection = PlayerDirection.left;
        break;
      case JoystickDirection.right:
      case JoystickDirection.upRight:
      case JoystickDirection.downRight:
        player.horizontalMovement = 1;
        //player.playerDirection = PlayerDirection.right;
        break;
      default:
        player.horizontalMovement = 0;
        //player.playerDirection = PlayerDirection.none;
        break;
    }
  }

}
