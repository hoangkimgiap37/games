import 'dart:math';

import 'package:flame/components.dart';
import 'package:jurassic_runner/game/dino_run/dino_run_game.dart';
import 'package:jurassic_runner/game/dino_run/components/power_up.dart';
import 'package:jurassic_runner/game/common/power_up_type.dart';

class PowerUpManager extends Component with HasGameRef<DinoRunGame> {
  final Random _random = Random();
  late Timer _timer;

  // Spawn less frequently than coins
  final double minSpawnInterval = 10.0;
  final double maxSpawnInterval = 20.0;

  PowerUpManager() {
    _timer = Timer(10, onTick: _spawnPowerUp, repeat: true);
  }

  @override
  void onMount() {
    super.onMount();
    _timer.start();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _timer.update(dt);
  }

  void _spawnPowerUp() {
    if (gameRef.paused) return;

    // Randomize next spawn time
    _timer.stop();
    final nextInterval = minSpawnInterval +
        _random.nextDouble() * (maxSpawnInterval - minSpawnInterval);
    _timer = Timer(nextInterval, onTick: _spawnPowerUp, repeat: true);
    _timer.start();

    // Determine spawn position
    // Match coin spawn heights for consistency
    final groundY = gameRef.size.y - 60;

    // Three height levels (same as coins):
    // - Ground: groundY - 10
    // - Low air: groundY - 30
    // - High air: groundY - 50
    final heightChoice = _random.nextDouble();
    final double spawnY;

    if (heightChoice < 0.5) {
      // 50% on ground (power-ups more accessible)
      spawnY = groundY - 10;
    } else if (heightChoice < 0.75) {
      // 25% low air
      spawnY = groundY - 30;
    } else {
      // 25% high air
      spawnY = groundY - 50;
    }

    // Spawn off-screen to the right
    final spawnX = gameRef.size.x + 50;

    // Random type
    final types = PowerUpType.values;
    final type = types[_random.nextInt(types.length)];

    final powerUp = PowerUp(
      position: Vector2(spawnX, spawnY),
      type: type,
    );

    gameRef.world.add(powerUp);
  }

  void removeAllPowerUps() {
    // Remove all power-ups from the game world
    gameRef.world.children.whereType<PowerUp>().toList().forEach((powerUp) {
      powerUp.removeFromParent();
    });
  }

  void reset() {
    _timer.stop();
    removeAllPowerUps(); // Remove all existing power-ups
    _timer = Timer(10, onTick: _spawnPowerUp, repeat: true);
    _timer.start();
  }
}
