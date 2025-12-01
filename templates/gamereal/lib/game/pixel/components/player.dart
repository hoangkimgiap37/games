import 'package:basic/game/pixel/components/fruit.dart';
import 'package:basic/game/pixel/components/saw.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../common/audio_manager.dart';
import '../config/pixel_config.dart';
import '../config/player_movement.dart';
import '../config/utils.dart';
import '../pixel_game.dart';
import '../style/assets.dart';
import 'CollisonBlock.dart';
import 'checkpoint.dart';
import 'chicken.dart';
import 'custom_hitbox.dart';

enum PlayerDirection { left, right, none }

class Player extends SpriteAnimationGroupComponent<PlayerMovement>
    with HasGameReference<PixelGame>, KeyboardHandler, CollisionCallbacks {
  String character;
  Player({
    position,
    this.character = 'Ninja Frog',
  }) : super(position: position);

  final double stepTime = 0.05;
  Vector2 startingPosition = Vector2.zero();
  int score = 0;
  bool isHit = false;
  final Timer _hitTimer = Timer(1);

  PlayerDirection playerDirection = PlayerDirection.none;

  double horizontalMovement = 0;
  double moveSpeed = 100;
  Vector2 velocity = Vector2.zero();
  bool isFacingRight = true;
  List<CollisionBlock> collisionBlocks = [];
  bool isOnGround = false;
  bool hasJumped = false;
  bool reachedCheckpoint = false;
  double fixedDeltaTime = 1 / 60;
  double accumulatedTime = 0;

  CustomHitbox hitbox = CustomHitbox(
    offsetX: 10,
    offsetY: 4,
    width: 14,
    height: 28,
  );

  @override
  Future<void> onLoad() async {
    // reset();
    //debugMode = true;
    final animationMap = {
      PlayerMovement.idle: _spriteAnimation('Idle', 11),
      PlayerMovement.running: _spriteAnimation('Run', 12),
      PlayerMovement.jumping: _spriteAnimation('Jump', 1),
      PlayerMovement.falling: _spriteAnimation('Fall', 1),
      PlayerMovement.hit: _spriteAnimation('Hit', 7)..loop = false,
      PlayerMovement.appearing: _specialSpriteAnimation('Appearing', 7),
      PlayerMovement.disappearing: _specialSpriteAnimation('Desappearing', 7)
    };

    // List of all animations
    animations = animationMap;

    current = PlayerMovement.idle;
    startingPosition = Vector2(position.x, position.y);

    add(RectangleHitbox(
      position: Vector2(hitbox.offsetX, hitbox.offsetY),
      size: Vector2(hitbox.width, hitbox.height),
    ));
    super.onLoad();
  }

  @override
  void update(double dt) {
    accumulatedTime += dt;

    while (accumulatedTime >= fixedDeltaTime) {
      if (!isHit && !reachedCheckpoint) {
        _updatePlayerState();
        _updatePlayerMovement(dt);
        _checkHorizontalCollisions();
        _applyGravity(dt);
        _checkVerticalCollisions();
        //  _hitTimer.update(dt);
      }
      accumulatedTime -= fixedDeltaTime;
    }
    super.update(dt);
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    final isKeyDown = event is KeyDownEvent;

    if (isKeyDown) {
      //final isSpace = keysPressed.contains(LogicalKeyboardKey.space);
      //  horizontalMovement = 0;
      final isLeftKeyPressed = keysPressed.contains(LogicalKeyboardKey.keyA) ||
          keysPressed.contains(LogicalKeyboardKey.arrowLeft);
      final isRightKeyPressed = keysPressed.contains(LogicalKeyboardKey.keyD) ||
          keysPressed.contains(LogicalKeyboardKey.arrowRight);

      horizontalMovement += isLeftKeyPressed ? -1 : 0;
      horizontalMovement += isRightKeyPressed ? 1 : 0;
      hasJumped = keysPressed.contains(LogicalKeyboardKey.space);
    }

    return super.onKeyEvent(event, keysPressed);
  }

  void jump(double dt) {
    AudioManager.instance.playSfx(PixelAssets.audioJump);
    velocity.y = -Config.jumpForce;
    debugPrint("position.y:${position.y}");
    debugPrint("velocity.y * dt:${velocity.y * dt}");
    position.y += velocity.y * dt;
    debugPrint("position.y:${position.y}");
    isOnGround = false;
    hasJumped = false;
    //current = PlayerMovement.idle;
  }

  SpriteAnimation _spriteAnimation(String state, int amount) {
    return SpriteAnimation.fromFrameData(
      game.images
          .fromCache('pixel/Main Characters/$character/$state (32x32).png'),
      SpriteAnimationData.sequenced(
        amount: amount,
        stepTime: stepTime,
        textureSize: Vector2.all(32),
      ),
    );
  }

  SpriteAnimation _specialSpriteAnimation(String state, int amount) {
    return SpriteAnimation.fromFrameData(
      game.images.fromCache('pixel/Main Characters/$state (96x96).png'),
      SpriteAnimationData.sequenced(
        amount: amount,
        stepTime: stepTime,
        textureSize: Vector2.all(96),
        loop: false,
      ),
    );
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    if (!reachedCheckpoint) {
      if ((other is Fruit) && (!isHit)) {
        other.collidedWithPlayer();
      }
      if ((other is Saw)) {
        _respawn();
      }

      if (other is Chicken) {
        other.collidedWithPlayer();
      }

      if ((other is Checkpoint) && !reachedCheckpoint) {
        _reachedCheckpoint();
      }
    }
    super.onCollisionStart(intersectionPoints, other);
    gameOver();
  }

  void gameOver() {
    /* FlameAudio.play(Assets.collision);
    game.overlays.add("gameOver");
    game.pauseEngine();
    game.isHit = true;
*/
  }

  void reset() {
    /*if (isMounted) {
      removeFromParent();
    }*/
    //anchor = Anchor.bottomLeft;
    //position = Vector2(32, game.virtualSize.y - 22);
    //size = Vector2.all(24);
    //current = PlayerMovement.idle;
    //isHit = false;
    //speedY = 0.0;
  }

  void run() {
    //current = PlayerMovement.run;
    isHit = false;
  }

  void hit() {
    isHit = true;
    AudioManager.instance.playSfx(PixelAssets.audioHit);
    current = PlayerMovement.hit;
    _hitTimer.start();
    //playerData.lives -= 1;
  }

  void _updatePlayerState() {
    PlayerMovement playerMovement = PlayerMovement.idle;
    if (velocity.x < 0 && scale.x > 0) {
      flipHorizontallyAroundCenter();
    } else if (velocity.x > 0 && scale.x < 0) {
      flipHorizontallyAroundCenter();
    }
    if (velocity.x < 0 || velocity.x > 0) {
      playerMovement = PlayerMovement.running;
    }
// check if Falling set to falling
    //if (velocity.y > 0) playerMovement = PlayerMovement.fall;

    // Checks if jumping, set to jumping
    if (velocity.y < 0) playerMovement = PlayerMovement.jumping;

    current = playerMovement;
  }

  void _updatePlayerMovement(double dt) {
    if (hasJumped && isOnGround) {
      jump(dt);
    }

    if (velocity.x > Config.gravity) {
      isOnGround = false;
    }

    velocity.x = horizontalMovement * moveSpeed;
    position.x += velocity.x * dt;
  }

  void _checkHorizontalCollisions() {
    for (final block in collisionBlocks) {
      if (!block.isPlatform) {
        if (checkCollision(this, block)) {
          if (velocity.x > 0) {
            velocity.x = 0;
            position.x = block.x - hitbox.offsetX - hitbox.width;
            break;
          }
          if (velocity.x < 0) {
            velocity.x = 0;
            position.x = block.x + block.width + hitbox.width + hitbox.offsetX;
            break;
          }
        }
      }
    }
  }

  void _applyGravity(double dt) {
    velocity.y += Config.gravity;
    velocity.y = velocity.y.clamp(-Config.jumpForce, Config.terminalVelocity);
    position.y += velocity.y * dt;
  }

  void _checkVerticalCollisions() {
    for (final block in collisionBlocks) {
      if (block.isPlatform) {
        if (checkCollision(this, block)) {
          if (velocity.y > 0) {
            velocity.y = 0;
            position.y = block.y - hitbox.height - hitbox.offsetY;
            isOnGround = true;
            break;
          }
        }
      } else {
        if (checkCollision(this, block)) {
          if (velocity.y > 0) {
            velocity.y = 0;
            position.y = block.y - hitbox.height - hitbox.offsetY;
            isOnGround = true;
            break;
          }
          if (velocity.y < 0) {
            velocity.y = 0;
            position.y = block.y + block.height - hitbox.offsetY;
          }
        }
      }
    }
  }

  void _respawn() async {
    AudioManager.instance.playSfx(PixelAssets.audioHit);
    const canMoveDuration = Duration(milliseconds: 400);

    isHit = true;
    current = PlayerMovement.hit;

    await animationTicker!.completed;
    animationTicker!.reset();

    scale.x = 1;
    position = startingPosition - Vector2.all(32);
    current = PlayerMovement.appearing;

    await animationTicker!.completed;
    animationTicker!.reset();
    velocity = Vector2.zero();
    position = startingPosition;
    _updatePlayerState();
    Future.delayed(canMoveDuration, () => isHit = false);
  }

  void _reachedCheckpoint() {
    AudioManager.instance.playSfx(PixelAssets.audioDisappear);
    reachedCheckpoint = true;
    if (scale.x > 0) {
      position = position - Vector2.all(32);
    } else {
      position = position + Vector2(32, -32);
    }
    current = PlayerMovement.disappearing;

    const reachedCheckpointDuration = Duration(milliseconds: 1300);
    Future.delayed(reachedCheckpointDuration, () {
      reachedCheckpoint = false;
      position = Vector2.all(-640);

      const waitingChangeDuration = Duration(seconds: 3);
      Future.delayed(waitingChangeDuration, () {
        game.loadNextLevel();
      });
    });
  }

  void collidedwithEnemy() {
    _respawn();
  }
}
