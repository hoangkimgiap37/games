import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';

class ParticleEffects {
  static final Random _random = Random();

  static ParticleSystemComponent createCoinSparkle(Vector2 position) {
    return ParticleSystemComponent(
      position: position,
      particle: Particle.generate(
        count: 10,
        lifespan: 0.5,
        generator: (i) {
          final speed = _random.nextDouble() * 100 + 50;
          final angle = _random.nextDouble() * 2 * pi;
          final velocity = Vector2(cos(angle), sin(angle)) * speed;

          return AcceleratedParticle(
            position: Vector2.zero(),
            speed: velocity,
            child: CircleParticle(
              radius: 2,
              paint: Paint()..color = Colors.yellow,
            ),
          );
        },
      ),
    );
  }

  static ParticleSystemComponent createDust(Vector2 position) {
    return ParticleSystemComponent(
      position: position,
      particle: Particle.generate(
        count: 5,
        lifespan: 0.3,
        generator: (i) {
          final speed = _random.nextDouble() * 20 + 10;
          final angle = _random.nextDouble() * pi; // Upward arc
          final velocity = Vector2(cos(angle), -sin(angle)) * speed;

          return AcceleratedParticle(
            position: Vector2.zero(),
            speed: velocity,
            child: CircleParticle(
              radius: 1.5,
              paint: Paint()..color = Colors.white.withOpacity(0.5),
            ),
          );
        },
      ),
    );
  }

  static ParticleSystemComponent createExplosion(Vector2 position) {
    return ParticleSystemComponent(
      position: position,
      particle: Particle.generate(
        count: 20,
        lifespan: 0.8,
        generator: (i) {
          final speed = _random.nextDouble() * 150 + 50;
          final angle = _random.nextDouble() * 2 * pi;
          final velocity = Vector2(cos(angle), sin(angle)) * speed;

          return AcceleratedParticle(
            position: Vector2.zero(),
            speed: velocity,
            child: ComputedParticle(
              renderer: (canvas, particle) {
                final paint = Paint()
                  ..color = Colors.orange.withOpacity(1 - particle.progress);
                canvas.drawCircle(
                    Offset.zero, 3 * (1 - particle.progress), paint);
              },
            ),
          );
        },
      ),
    );
  }

  static ParticleSystemComponent createPowerUpPickup(
      Vector2 position, Color color) {
    return ParticleSystemComponent(
      position: position,
      particle: Particle.generate(
        count: 15,
        lifespan: 0.6,
        generator: (i) {
          final speed = _random.nextDouble() * 120 + 30;
          final angle = _random.nextDouble() * 2 * pi;
          final velocity = Vector2(cos(angle), sin(angle)) * speed;

          return AcceleratedParticle(
            position: Vector2.zero(),
            speed: velocity,
            child: CircleParticle(
              radius: 2.5,
              paint: Paint()..color = color,
            ),
          );
        },
      ),
    );
  }
}
