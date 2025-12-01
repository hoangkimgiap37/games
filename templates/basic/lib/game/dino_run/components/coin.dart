import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../dino_run_game.dart';
import '../effects/particle_effects.dart';
import '../../common/audio_manager.dart';
import '../../common/achievement.dart';
import 'dino.dart';
import '../../common/game_theme.dart';

class Coin extends PositionComponent
    with HasGameReference<DinoRunGame>, CollisionCallbacks {
  final int value;
  bool isCollected = false;

  Coin({
    super.position,
    this.value = 10,
  }) : super(
          size: Vector2.all(16), // 12 -> 16
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    // Add circular hitbox
    add(CircleHitbox(
      radius: 8, // 6 -> 8
      position: size / 2,
      anchor: Anchor.center,
    ));

    // Add visual components
    _createVisual();

    return super.onLoad();
  }

  void _createVisual() {
    // Background circle with gradient effect (simulated with two circles)
    final outerCircle = CircleComponent(
      radius: 8, // 6 -> 8
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = const Color(0xFFFFD700) // Gold
        ..style = PaintingStyle.fill,
    );
    add(outerCircle);

    // Inner circle for depth
    final innerCircle = CircleComponent(
      radius: 6, // 4.7 -> 6
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = const Color(0xFFFFA500) // Orange-gold
        ..style = PaintingStyle.fill,
    );
    add(innerCircle);

    // Border
    final border = CircleComponent(
      radius: 8, // 6 -> 8
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = const Color(0xFFDAA520) // Darker gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1, // 0.7 -> 1
    );
    add(border);

    // Coin icon (dollar sign)
    add(TextComponent(
      text: '\$',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9, // 7 -> 9
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              color: Colors.black45,
              blurRadius: 1.5, // 1 -> 1.5
            ),
          ],
        ),
      ),
      anchor: Anchor.center,
      position: size / 2,
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x -= 200 *
        dt *
        game.gameSpeed; // Move left with the world (adjust speed as needed)

    if (position.x < -100) {
      removeFromParent();
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (!isCollected && other is Dino) {
      _collect();
    }
  }

  void _collect() {
    if (isCollected) return;
    isCollected = true;

    debugPrint(
        '💰 [Coin] Collecting coin with value=$value at position=$position');
    debugPrint(
        '💰 [Coin] Before: totalCoins=${game.playerData.totalCoins}, coinCount=${game.playerData.coinCount}');

    // Add coins to player data (persistent)
    game.playerData.addCoins(value);

    // Update in-game coin count (for current session display)
    game.playerData.coinCount += value;

    debugPrint(
        '💰 [Coin] After: totalCoins=${game.playerData.totalCoins}, coinCount=${game.playerData.coinCount}');

    // Play coin collection sound
    AudioManager.instance.playSfx(activeTheme.coinSound);

    // Track achievement: Coin Collector
    game.achievementManager.updateProgress(AchievementType.collectCoins, value);

    // Increment combo
    game.comboManager.incrementCombo();

    // Add sparkle particle effect
    game.world.add(ParticleEffects.createCoinSparkle(position));

    // Remove coin from game
    removeFromParent();
  }
}
