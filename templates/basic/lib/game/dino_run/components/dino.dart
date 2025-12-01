import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';
import '../config/dino_config.dart';
import '../config/dino_movement.dart';
import '../dino_run_game.dart';
import '../../common/audio_manager.dart';
import '../../common/player_data.dart';
import '../style/assets.dart';
import 'enemy.dart';
import 'coin.dart';
import '../../common/power_up_type.dart';
import '../../common/achievement.dart';
import '../effects/particle_effects.dart';

class Dino extends SpriteAnimationGroupComponent<DinoMovement>
    with HasGameReference<DinoRunGame>, CollisionCallbacks {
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

  Dino(ui.Image image, this.playerData)
      : super.fromFrameData(image, _animationMap);

  int score = 0;
  // 0-3 : Idle
  // 4-10 : Run
  // 11-13 : Kick
  // 14-16 : Hit
  // 17-23 : Sprint

  // Power-up states
  final Map<PowerUpType, Timer> activePowerUps = {};
  bool get hasShield => activePowerUps.containsKey(PowerUpType.shield);
  bool get hasMagnet => activePowerUps.containsKey(PowerUpType.magnet);
  bool get canDoubleJump => activePowerUps.containsKey(PowerUpType.doubleJump);
  bool _doubleJumpUsed = false;

  // Visual effect components for power-ups
  final List<Component> _shieldEffects = [];
  final List<Component> _magnetEffects = [];
  final List<Component> _doubleJumpEffects = [];
  Timer? _speedBoostParticleTimer;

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
    // Update power-up timers
    for (final type in activePowerUps.keys.toList()) {
      activePowerUps[type]?.update(dt);
    }
    activePowerUps.removeWhere((type, timer) => timer.finished);

    // Update speed boost particle timer
    _speedBoostParticleTimer?.update(dt);

    _hitTimer.update(dt);
    super.update(dt);
    speedY += Config.gravity * dt;
    position.y += speedY * dt;
    //position.y += Config.birthVelocity * dt;
    if (isOnGround()) {
      if (speedY > 0) {
        // Only spawn dust if we were falling
        spawnDust();
      }
      position.y = yMax;
      speedY = 0.0;
      _doubleJumpUsed = false; // Reset double jump on ground
      if ((current != DinoMovement.hit) && (current != DinoMovement.run)) {
        if (activePowerUps.containsKey(PowerUpType.speedBoost)) {
          current = DinoMovement.sprint;
        } else {
          current = DinoMovement.run;
        }
      }
      gameOver();
    }
  }

  bool isOnGround() {
    return position.y >= yMax;
  }

  void jump() {
    if (isOnGround()) {
      _performJump();
    } else if (canDoubleJump && !_doubleJumpUsed) {
      _performJump();
      _doubleJumpUsed = true;
      spawnDust(); // Spawn dust for double jump visual
    }
  }

  void _performJump() {
    speedY = -300;
    current = DinoMovement.idle;
    AudioManager.instance.playSfx(DinoAssets.audioJump14);

    // Track achievement: First Jump
    game.achievementManager.updateProgress(AchievementType.playGames, 1);
    // Note: Using playGames as placeholder for jump count or just generic action
  }

  void activatePowerUp(PowerUpType type) {
    final config = PowerUpConfig.get(type);

    // If already active, just reset the timer
    if (activePowerUps.containsKey(type)) {
      activePowerUps[type]!.reset();
      return;
    }

    // Track achievement: Power User
    game.achievementManager.updateProgress(AchievementType.usePowerUps, 1);

    // Activate effect
    switch (type) {
      case PowerUpType.speedBoost:
        game.gameSpeed *= 1.5;
        current = DinoMovement.sprint; // Switch to sprint animation
        _addSpeedBoostEffect();
        break;
      case PowerUpType.shield:
        _addShieldEffect();
        break;
      case PowerUpType.magnet:
        _addMagnetEffect();
        break;
      case PowerUpType.doubleJump:
        _doubleJumpUsed = false;
        _addDoubleJumpEffect();
        break;
    }

    // Start timer
    activePowerUps[type] = Timer(
      config.duration.inSeconds.toDouble(),
      onTick: () => _deactivatePowerUp(type),
    );
  }

  void _deactivatePowerUp(PowerUpType type) {
    switch (type) {
      case PowerUpType.speedBoost:
        game.gameSpeed /= 1.5;
        if (isOnGround() && current != DinoMovement.hit) {
          current = DinoMovement.run; // Revert to run animation
        }
        _removeSpeedBoostEffect();
        break;
      case PowerUpType.shield:
        _removeShieldEffect();
        break;
      case PowerUpType.magnet:
        _removeMagnetEffect();
        break;
      case PowerUpType.doubleJump:
        _removeDoubleJumpEffect();
        break;
    }
    activePowerUps.remove(type);
  }

  // Visual effect methods
  void _addShieldEffect() {
    _removeShieldEffect(); // Clear existing if any

    // Vibrant cyan-blue shield with multiple layers
    // Outer glow layer
    final outerGlow = CircleComponent(
      radius: 25,
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = const Color(0xFF00BCD4).withOpacity(0.2) // Cyan glow
        ..style = PaintingStyle.fill,
    );
    add(outerGlow);
    _shieldEffects.add(outerGlow);

    // Pulsing effect for outer glow
    outerGlow.add(
      ScaleEffect.by(
        Vector2.all(1.15),
        EffectController(
          duration: 1,
          infinite: true,
          reverseDuration: 1,
        ),
      ),
    );

    // Main shield circle - bright blue
    final mainShield = CircleComponent(
      radius: 22,
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = const Color(0xFF2196F3).withOpacity(0.4) // Bright blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
    add(mainShield);
    _shieldEffects.add(mainShield);

    // Add rotation effect
    mainShield.add(
      RotateEffect.by(
        2 * pi,
        EffectController(duration: 1.5, infinite: true),
      ),
    );

    // Inner sparkle ring
    final sparkleRing = CircleComponent(
      radius: 18,
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = Colors.white.withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    add(sparkleRing);
    _shieldEffects.add(sparkleRing);

    sparkleRing.add(
      RotateEffect.by(
        -2 * pi,
        EffectController(duration: 2, infinite: true),
      ),
    );
  }

  void _removeShieldEffect() {
    for (final component in _shieldEffects) {
      component.removeFromParent();
    }
    _shieldEffects.clear();
  }

  void _addSpeedBoostEffect() {
    // Vibrant orange-red trail particles with speed lines
    _speedBoostParticleTimer = Timer(
      0.08, // Faster spawn
      repeat: true,
      onTick: () {
        // Main trail particles - orange
        game.add(
          ParticleSystemComponent(
            particle: Particle.generate(
              count: 5, // More particles
              lifespan: 0.6,
              generator: (i) => AcceleratedParticle(
                acceleration: Vector2(Random().nextDouble() * 60 - 30,
                    Random().nextDouble() * 20 - 10),
                child: CircleParticle(
                  radius: Random().nextDouble() * 3 + 1,
                  paint: Paint()
                    ..color = Color.lerp(
                      const Color(0xFFFF5722), // Deep orange
                      const Color(0xFFFFB74D), // Light orange
                      Random().nextDouble(),
                    )!
                        .withOpacity(0.8),
                ),
              ),
            ),
            position: position.clone() + Vector2(0, size.y / 2),
          ),
        );

        // Speed lines effect
        if (Random().nextDouble() < 0.3) {
          game.add(
            ParticleSystemComponent(
              particle: Particle.generate(
                count: 2,
                lifespan: 0.3,
                generator: (i) => AcceleratedParticle(
                  acceleration: Vector2(-200, 0),
                  child: CircleParticle(
                    radius: 1.5,
                    paint: Paint()..color = Colors.yellow.withOpacity(0.7),
                  ),
                ),
              ),
              position: position.clone() + Vector2(size.x, size.y / 2),
            ),
          );
        }
      },
    );
  }

  void _removeSpeedBoostEffect() {
    _speedBoostParticleTimer?.stop();
    _speedBoostParticleTimer = null;
  }

  void _addMagnetEffect() {
    _removeMagnetEffect(); // Clear existing

    // Vibrant purple-pink pulsing aura with multiple layers
    // Outer pink glow
    final outerAura = CircleComponent(
      radius: 32,
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = const Color(0xFFE91E63).withOpacity(0.15) // Pink
        ..style = PaintingStyle.fill,
    );
    add(outerAura);
    _magnetEffects.add(outerAura);

    outerAura.add(
      ScaleEffect.by(
        Vector2.all(1.25),
        EffectController(
          duration: 1.2,
          infinite: true,
          reverseDuration: 1.2,
        ),
      ),
    );

    // Main purple circle
    final mainMagnet = CircleComponent(
      radius: 28,
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = const Color(0xFF9C27B0).withOpacity(0.25) // Purple
        ..style = PaintingStyle.fill,
    );
    add(mainMagnet);
    _magnetEffects.add(mainMagnet);

    // Add pulsing effect
    mainMagnet.add(
      ScaleEffect.by(
        Vector2.all(1.2),
        EffectController(
          duration: 0.8,
          infinite: true,
          reverseDuration: 0.8,
        ),
      ),
    );

    // Inner bright ring
    final innerRing = CircleComponent(
      radius: 24,
      position: size / 2,
      anchor: Anchor.center,
      paint: Paint()
        ..color = const Color(0xFFBA68C8).withOpacity(0.4) // Light purple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    add(innerRing);
    _magnetEffects.add(innerRing);
  }

  void _removeMagnetEffect() {
    for (final component in _magnetEffects) {
      component.removeFromParent();
    }
    _magnetEffects.clear();
  }

  void _addDoubleJumpEffect() {
    _removeDoubleJumpEffect(); // Clear existing

    // Vibrant lime-green bouncing glow at feet
    // Outer glow
    final outerGlow = CircleComponent(
      radius: 18,
      position: Vector2(size.x / 2, size.y),
      anchor: Anchor.center,
      paint: Paint()
        ..color = const Color(0xFF8BC34A).withOpacity(0.3) // Light green
        ..style = PaintingStyle.fill,
    );
    add(outerGlow);
    _doubleJumpEffects.add(outerGlow);

    outerGlow.add(
      ScaleEffect.by(
        Vector2.all(1.3),
        EffectController(
          duration: 0.4,
          infinite: true,
          reverseDuration: 0.4,
        ),
      ),
    );

    // Main green glow
    final mainGlow = CircleComponent(
      radius: 16,
      position: Vector2(size.x / 2, size.y),
      anchor: Anchor.center,
      paint: Paint()
        ..color = const Color(0xFF4CAF50).withOpacity(0.5) // Green
        ..style = PaintingStyle.fill,
    );
    add(mainGlow);
    _doubleJumpEffects.add(mainGlow);

    // Add bouncing glow pulsing
    mainGlow.add(
      OpacityEffect.fadeOut(
        EffectController(
          duration: 0.3,
          infinite: true,
          reverseDuration: 0.3,
        ),
      ),
    );

    // Bright inner core
    final core = CircleComponent(
      radius: 12,
      position: Vector2(size.x / 2, size.y),
      anchor: Anchor.center,
      paint: Paint()
        ..color = const Color(0xFF81C784).withOpacity(0.7) // Lighter green
        ..style = PaintingStyle.fill,
    );
    add(core);
    _doubleJumpEffects.add(core);
  }

  void _removeDoubleJumpEffect() {
    for (final component in _doubleJumpEffects) {
      component.removeFromParent();
    }
    _doubleJumpEffects.clear();
  }

  @override
  void onCollisionStart(
      Set<Vector2> intersectionPoints, PositionComponent other) {
    if ((other is Enemy) && (!isHit)) {
      if (hasShield) {
        // Shield protects from hit, but consumes the shield
        _deactivatePowerUp(PowerUpType.shield);
        game.add(ParticleEffects.createExplosion(intersectionPoints.first));
        AudioManager.instance.playSfx(DinoAssets.audioHurt7);

        // Remove the enemy to prevent further collisions
        other.removeFromParent();
      } else {
        hit();
      }
    } else if (other is Coin) {
      // Coin collection handled in Coin component now
    }
    super.onCollisionStart(intersectionPoints, other);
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

    // Clear power-ups
    activePowerUps.clear();
    game.gameSpeed = 1.0; // Reset speed
  }

  void run() {
    current = DinoMovement.run;
    isHit = false;
  }

  void hit() {
    isHit = true;
    AudioManager.instance.playSfx(DinoAssets.audioHurt7);
    current = DinoMovement.hit;
    _hitTimer.start();
    playerData.lives -= 1;
  }

  void spawnDust() {
    game.add(ParticleEffects.createDust(position.clone() + Vector2(12, 24)));
  }

  void spawnSparkle(Vector2 position) {
    game.add(ParticleEffects.createCoinSparkle(position));
  }
}
