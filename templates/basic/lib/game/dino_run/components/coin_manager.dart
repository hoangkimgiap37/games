import 'dart:math';

import 'package:flame/components.dart';
import 'package:jurassic_runner/game/dino_run/dino_run_game.dart';
import 'package:jurassic_runner/game/dino_run/components/coin.dart';

class CoinManager extends Component with HasGameRef<DinoRunGame> {
  final Random _random = Random();
  late Timer _timer;

  // Configurable spawn interval
  final double minSpawnInterval = 2.0;
  final double maxSpawnInterval = 4.0;

  CoinManager() {
    _timer = Timer(2, onTick: _spawnCoin, repeat: true);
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

  void _spawnCoin() {
    if (gameRef.paused) return;

    // Randomize next spawn time
    _timer.stop();
    final nextInterval = minSpawnInterval +
        _random.nextDouble() * (maxSpawnInterval - minSpawnInterval);
    _timer = Timer(nextInterval, onTick: _spawnCoin, repeat: true);
    _timer.start();

    // Determine spawn position
    // Dino can jump to approximately 100 pixels high (speedY = -300, gravity pulls back)
    // Ground level is at size.y - 60
    final groundY = gameRef.size.y - 60;

    // Three height levels:
    // - Ground: groundY - 10 (just above ground)
    // - Low air: groundY - 30 (easy jump)
    // - High air: groundY - 50 (max single jump height ~56px)
    final heightChoice = _random.nextDouble();
    final double spawnY;

    if (heightChoice < 0.4) {
      // 40% on ground
      spawnY = groundY - 10;
    } else if (heightChoice < 0.7) {
      // 30% low air
      spawnY = groundY - 30;
    } else {
      // 30% high air
      spawnY = groundY - 50;
    }

    // Spawn off-screen to the right
    final spawnX = gameRef.size.x + 50;

    final coin = Coin(
      position: Vector2(spawnX, spawnY),
    );

    gameRef.world.add(coin);
  }

  void removeAllCoins() {
    // Remove all coins from the game world
    gameRef.world.children.whereType<Coin>().toList().forEach((coin) {
      coin.removeFromParent();
    });
  }

  void reset() {
    _timer.stop();
    removeAllCoins(); // Remove all existing coins
    _timer = Timer(2, onTick: _spawnCoin, repeat: true);
    _timer.start();
  }
}
