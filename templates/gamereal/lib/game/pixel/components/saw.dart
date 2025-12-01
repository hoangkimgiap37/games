import 'dart:async';

import 'package:basic/game/pixel/components/custom_hitbox.dart';
import 'package:basic/game/pixel/pixel_game.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';


class Saw extends SpriteAnimationComponent
    with HasGameReference<PixelGame>, CollisionCallbacks {
  final bool isVertical;
  final double offNeg;
  final double offPos;

  Saw({
     this.isVertical = false,
     this.offNeg = 0,
     this.offPos = 0,
    position,
    size,
  }): super(position: position,size: size);

  static const stepTime = 0.05;
  static const double sawSpeed = 0.03;
  static const moveSpeed = 50;
  static const tileSize = 16;
  double moveDirection = 1;
  double rangeReg = 0;
  double rangePos = 0;

  final hitbox = CustomHitbox(offsetX: 10, offsetY: 10, width: 12, height: 12);
  bool _collected = false;


  @override
  FutureOr<void> onLoad() {
    priority = -1;

    if(isVertical){
      rangeReg = position.y - offNeg * tileSize;
      rangePos = position.y + offPos * tileSize;
    }else{
      rangeReg = position.x - offNeg * tileSize;
      rangePos = position.x + offPos * tileSize;
    }

    add(
      RectangleHitbox(
        position: Vector2(hitbox.offsetX, hitbox.offsetY),
        size: Vector2(hitbox.width, hitbox.height),
        collisionType: CollisionType.passive,
      ),
    );

    animation = SpriteAnimation.fromFrameData(
      game.images.fromCache('pixel/Traps/Saw/On (38x38).png'),
      SpriteAnimationData.sequenced(
        amount: 8,
        stepTime: stepTime,
        textureSize: Vector2.all(38),
      ),
    );

    return super.onLoad();
  }

  @override
  void update(double dt) {
    if(isVertical){
      _moveVertically(dt);
    }else{
      _moveHorizontally(dt);
    }
    super.update(dt);
  }

  void collidedWithPlayer() async {
    if(!_collected){
      animation = SpriteAnimation.fromFrameData(
        game.images.fromCache('pixel/Items/Fruits/Collected.png'),
        SpriteAnimationData.sequenced(
          amount: 6,
          stepTime: stepTime,
          textureSize: Vector2.all(32),
        ),
      );
      _collected = true;
    }
    Future.delayed(const Duration(milliseconds: 400),() => removeFromParent());
  }

  void _moveVertically(double dt) {
    if(position.y >= rangePos){
      moveDirection = -1;
    }else if(position.y <= rangeReg){
      moveDirection = 1;
    }
    position.y += moveDirection * moveSpeed * dt;
  }

  void _moveHorizontally(double dt) {
    if(position.x >= rangePos){
      moveDirection = -1;
    }else if(position.x <= rangeReg){
      moveDirection = 1;
    }
    position.x += moveDirection * moveSpeed * dt;
  }

}