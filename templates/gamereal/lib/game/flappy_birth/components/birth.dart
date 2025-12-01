import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';

import '../../../style/assets.dart';
import '../birth_movement.dart';
import '../config.dart';
import '../flappy_birth_game.dart';

class Birth extends SpriteGroupComponent<BirthMovement>
    with HasGameReference<FlappyBirthGame>, CollisionCallbacks {
  Birth();

  int score = 0;

  @override
  Future<void> onLoad() async {
    final birdMidFlap = await game.loadSprite(Assets.birdMidFlap);
    final birdUpFlap = await game.loadSprite(Assets.birdUpFlap);
    final birdDownFlap = await game.loadSprite(Assets.birdDownFlap);

    size = Vector2(50, 40);
    position = Vector2(50, game.size.y / 2 - size.y / 2);
    sprites = {
      BirthMovement.middle: birdMidFlap,
      BirthMovement.up: birdUpFlap,
      BirthMovement.down: birdDownFlap
    };
    current = BirthMovement.middle;
    add(CircleHitbox());

    super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += Config.birthVelocity * dt;
    if (position.y < 1) {
      gameOver();
    }
  }

  void fly() {
    if (!isLoaded) return;
    add(MoveByEffect(Vector2(0, Config.gravity),
        EffectController(duration: 0.2, curve: Curves.decelerate),
        onComplete: () => current = BirthMovement.down));
    current = BirthMovement.up;
    FlameAudio.play(Assets.flying);
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    gameOver();
    debugPrint("Collision Start");
  }

  void gameOver() {
    FlameAudio.play(Assets.collision);
    game.overlays.add("gameOver");
    game.pauseEngine();
    game.isHit = true;
  }

  void reset() {
    position = Vector2(50, game.size.y / 2 - size.y / 2);
    score = 0;
  }
}
