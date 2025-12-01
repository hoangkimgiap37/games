import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

import '../dino_run_game.dart';
import '../../common/power_up_type.dart';
import '../../common/audio_manager.dart';
import 'dino.dart';
import '../effects/particle_effects.dart';
import '../../common/game_theme.dart';

class PowerUp extends PositionComponent
    with HasGameReference<DinoRunGame>, CollisionCallbacks {
  final PowerUpType type;
  late final PowerUpConfig config;
  bool isCollected = false;

  PowerUp({
    required Vector2 position,
    required this.type,
  }) : super(
          position: position,
          size: Vector2.all(24), // 16 -> 24
          anchor: Anchor.center,
        ) {
    config = PowerUpConfig.get(type);
  }

  @override
  Future<void> onLoad() async {
    // Add circular hitbox
    add(CircleHitbox(
      radius: 12, // 8 -> 12
      position: size / 2,
      anchor: Anchor.center,
    ));

    // Add visual components
    _createVisual();

    return super.onLoad();
  }

  void _createVisual() {
    // Get vibrant colors for this power-up type
    final colors = _getVibrantColors();

    // Large outer glow with pulsing effect
    final outerGlow = CircleComponent(
      radius: 14,
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = colors['glow']!.withOpacity(0.4)
        ..style = PaintingStyle.fill,
    );
    add(outerGlow);

    // Add pulsing to outer glow
    outerGlow.add(
      ScaleEffect.by(
        Vector2.all(1.2),
        EffectController(
          duration: 0.8,
          infinite: true,
          reverseDuration: 0.8,
        ),
      ),
    );

    // Main circle with gradient effect (simulated with two circles)
    final mainCircle = CircleComponent(
      radius: 10,
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = colors['main']!
        ..style = PaintingStyle.fill,
    );
    add(mainCircle);

    // Inner lighter circle for depth
    final innerCircle = CircleComponent(
      radius: 7,
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = colors['light']!
        ..style = PaintingStyle.fill,
    );
    add(innerCircle);

    // Bright border with glow
    final border = CircleComponent(
      radius: 10,
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    add(border);

    // Material Icon with proper font
    add(TextComponent(
      text: String.fromCharCode(config.icon.codePoint),
      textRenderer: TextPaint(
        style: TextStyle(
          fontFamily: config.icon.fontFamily,
          package: config.icon.fontPackage,
          color: Colors.white,
          fontSize: 13,
          shadows: const [
            Shadow(
              color: Colors.black87,
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
      ),
      anchor: Anchor.center,
      position: size / 2,
    ));
  }

  Map<String, Color> _getVibrantColors() {
    switch (type) {
      case PowerUpType.shield:
        return {
          'glow': const Color(0xFF00BCD4), // Cyan
          'main': const Color(0xFF2196F3), // Blue
          'light': const Color(0xFF64B5F6), // Light Blue
        };
      case PowerUpType.speedBoost:
        return {
          'glow': const Color(0xFFFF9800), // Orange
          'main': const Color(0xFFFF5722), // Deep Orange
          'light': const Color(0xFFFFB74D), // Light Orange
        };
      case PowerUpType.magnet:
        return {
          'glow': const Color(0xFFE91E63), // Pink
          'main': const Color(0xFF9C27B0), // Purple
          'light': const Color(0xFFBA68C8), // Light Purple
        };
      case PowerUpType.doubleJump:
        return {
          'glow': const Color(0xFF8BC34A), // Light Green
          'main': const Color(0xFF4CAF50), // Green
          'light': const Color(0xFF81C784), // Lighter Green
        };
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x -= 200 * dt * game.gameSpeed;

    if (position.x < -100) {
      removeFromParent();
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (!isCollected && other is Dino) {
      _collect(other);
    }
  }

  void _collect(Dino dino) {
    if (isCollected) return;
    isCollected = true;

    // Activate power-up on Dino
    dino.activatePowerUp(type);

    // Play sound
    AudioManager.instance.playSfx(activeTheme.powerUpSound);

    // Add particle effect
    game.add(ParticleEffects.createPowerUpPickup(position, config.color));

    removeFromParent();
  }
}
