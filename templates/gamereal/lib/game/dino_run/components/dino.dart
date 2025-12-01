import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../config/dino_config.dart';
import '../config/dino_movement.dart';
import '../dino_run_game.dart';
import '../../common/audio_manager.dart';
import '../../common/player_data.dart';
import '../style/assets.dart';
import 'enemy.dart';

class Dino extends SpriteAnimationGroupComponent<DinoMovement> with HasGameReference<DinoRunGame>, CollisionCallbacks{
  final PlayerData playerData;
  static final _animationMap = {
    DinoMovement.idle: SpriteAnimationData.sequenced(
      amount: 4,
      stepTime: 0.1,
      textureSize: Vector2.all(24),
    ),
    DinoMovement.run: SpriteAnimationData.sequenced(
      amount: 6,
      stepTime: 0.1,
      textureSize: Vector2.all(24),
      texturePosition: Vector2((4) * 24, 0),
    ),
    DinoMovement.kick: SpriteAnimationData.sequenced(
      amount: 4,
      stepTime: 0.1,
      textureSize: Vector2.all(24),
      texturePosition: Vector2((4 + 6) * 24, 0),
    ),
    DinoMovement.hit: SpriteAnimationData.sequenced(
      amount: 3,
      stepTime: 0.1,
      textureSize: Vector2.all(24),
      texturePosition: Vector2((4 + 6 + 4) * 24, 0),
    ),
    DinoMovement.sprint: SpriteAnimationData.sequenced(
      amount: 7,
      stepTime: 0.1,
      textureSize: Vector2.all(24),
      texturePosition: Vector2((4 + 6 + 4 + 3) * 24, 0),
    ),
  };

  Dino(Image image, this.playerData)
      : super.fromFrameData(image, _animationMap);


  int score = 0;
  // 0-3 : Idle
  // 4-10 : Run
  // 11-13 : Kick
  // 14-16 : Hit
  // 17-23 : Sprint

  bool isHit = false;
  final Timer _hitTimer = Timer(1);


  double speedY = 0.0;
  double yMax = 0.0;


  @override
  Future<void> onMount() async {
    reset();

    add(
      RectangleHitbox.relative(
        Vector2(0.5, 0.7),
        parentSize: size,
        position: Vector2(size.x * 0.5, size.y * 0.3) / 2,
      ),
    );
    yMax = y;
    /// Set the callback for [_hitTimer].
    _hitTimer.onTick = () {
      current = DinoMovement.run;
      isHit = false;
    };
    super.onMount();
  }


  @override
  void update(double dt) {
    _hitTimer.update(dt);
    super.update(dt);
    speedY += Config.gravity * dt;
    position.y += speedY * dt;
    //position.y += Config.birthVelocity * dt;
    if(isOnGround()){
      position.y = yMax;
      speedY = 0.0;
      if ((current != DinoMovement.hit) &&
          (current != DinoMovement.run)) {
        current = DinoMovement.run;
      }
      gameOver();
    }
  }

  bool isOnGround(){
    return position.y >= yMax;
  }

  void jump() {
    if(isOnGround()) {
      speedY = -300;
      current = DinoMovement.idle;
      AudioManager.instance.playSfx(DinoAssets.audioJump14);
    }

  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints,
      PositionComponent other){
   if ((other is Enemy) && (!isHit)) {
      hit();
    }
    super.onCollisionStart(intersectionPoints, other);
    gameOver();
  }

  void gameOver() {
  /*  FlameAudio.play(Assets.collision);
    game.overlays.add("gameOver");
    game.pauseEngine();
    game.isHit = true;*/
  }

  void reset() {
    if (isMounted) {
      removeFromParent();
    }
    anchor = Anchor.bottomLeft;
    position = Vector2(32, game.virtualSize.y - 22);
    size = Vector2.all(24);
    current = DinoMovement.run;
    isHit = false;
    speedY = 0.0;
  }

  void run(){
    current = DinoMovement.run;
    isHit = false;
  }

  void hit(){
    isHit = true;
    AudioManager.instance.playSfx(DinoAssets.audioHurt7);
    current = DinoMovement.hit;
    _hitTimer.start();
    playerData.lives -= 1;

  }

}