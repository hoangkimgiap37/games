import 'dart:async';

import 'package:basic/game/pixel/components/custom_hitbox.dart';
import 'package:basic/game/pixel/pixel_game.dart';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../../common/audio_manager.dart';
import '../style/assets.dart';

class Fruit extends SpriteAnimationComponent
    with HasGameReference<PixelGame>, CollisionCallbacks {
  final String fruit;
  Fruit({
    this.fruit = "Apple",
    position,
    size,
  }): super(position: position,size: size);

  static const stepTime = 0.05;
  final hitbox = CustomHitbox(offsetX: 10, offsetY: 10, width: 12, height: 12);

  bool collected = false;

  @override
  FutureOr<void> onLoad() {
    priority = -1;

    add(
      RectangleHitbox(
        position: Vector2(hitbox.offsetX, hitbox.offsetY),
        size: Vector2(hitbox.width, hitbox.height),
        collisionType: CollisionType.passive,
      ),
    );

    animation = SpriteAnimation.fromFrameData(
      game.images.fromCache('pixel/Items/Fruits/$fruit.png'),
      SpriteAnimationData.sequenced(
        amount: 17,
        stepTime: stepTime,
        textureSize: Vector2.all(32),
      ),
    );

    return super.onLoad();
  }


  void collidedWithPlayer() async {
    if (!collected) {
      collected = true;
      AudioManager.instance.playSfx(PixelAssets.audioCollectFruit);

      animation = SpriteAnimation.fromFrameData(
        game.images.fromCache('pixel/Items/Fruits/Collected.png'),
        SpriteAnimationData.sequenced(
            amount: 6,
            stepTime: stepTime,
            textureSize: Vector2.all(32),
            loop: false
        ),
      );
      await animationTicker?.completed;
      removeFromParent();
    }
  }

}