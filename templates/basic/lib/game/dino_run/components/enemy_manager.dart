import 'dart:math';

import 'package:jurassic_runner/game/dino_run/components/enemy.dart';
import 'package:jurassic_runner/game/dino_run/components/coin.dart';
import 'package:jurassic_runner/game/dino_run/style/assets.dart';
import 'package:flame/components.dart';

import '../dino_run_game.dart';
import '../model/enemy_data.dart';

class EnemyManager extends Component with HasGameReference<DinoRunGame> {
  final List<EnemyData> _data = [];

  // Random generator required for randomly selecting enemy type.
  final Random _random = Random();

  // Timer to decide when to spawn next enemy.
  late final Timer _timer;
  final Timer _coinTimer =
      Timer(1.5, repeat: true); // Spawn coins every 1.5 seconds

  final double speedMultiplier;

  EnemyManager({
    double spawnInterval = 2.0,
    this.speedMultiplier = 1.0,
  }) {
    _timer = Timer(spawnInterval, repeat: true);
    _timer.onTick = spawnRandomEnemy;
    _coinTimer.onTick = spawnCoin;
  }

  @override
  void onMount() {
    if (_data.isEmpty) {
      _data.addAll([
        EnemyData(
          image: game.images.fromCache(DinoAssets.enemyAngryPig),
          nFrames: 16,
          stepTime: 0.1,
          textureSize: Vector2(36, 30),
          speedX: 80 * speedMultiplier,
          canFly: false,
        ),
        EnemyData(
          image: game.images.fromCache(DinoAssets.enemyBat),
          nFrames: 7,
          stepTime: 0.1,
          textureSize: Vector2(46, 30),
          speedX: 100 * speedMultiplier,
          canFly: true,
        ),
        EnemyData(
          image: game.images.fromCache(DinoAssets.enemyRino),
          nFrames: 6,
          stepTime: 0.09,
          textureSize: Vector2(52, 34),
          speedX: 150 * speedMultiplier,
          canFly: false,
        ),
      ]);
    }
    _timer.start();
    _coinTimer.start();
    super.onMount();
  }

  @override
  void update(double dt) {
    _timer.update(dt);
    _coinTimer.update(dt);
    super.update(dt);
  }

  void spawnCoin() {
    if (_random.nextDouble() < 0.3) {
      // 30% chance to spawn a coin
      final coin = Coin(
        position: Vector2(
          game.virtualSize.x + 32,
          game.virtualSize.y -
              24 -
              (_random.nextDouble() * 50), // Random height
        ),
      );
      game.world.add(coin);
    }
  }

  void spawnRandomEnemy() {
    final index = _random.nextInt(_data.length);
    final enemyData = _data[index];
    final enemy = Enemy(enemyData);

    enemy.anchor = Anchor.bottomLeft;
    enemy.position = Vector2(
      game.virtualSize.x + 32,
      game.virtualSize.y - 24,
    );

    // If this enemy can fly, set its y position randomly.
    if (enemyData.canFly) {
      final newHeight = _random.nextDouble() * 2 * enemyData.textureSize.y;
      enemy.position.y -= newHeight;
    }

    // Due to the size of our viewport, we can
    // use textureSize as size for the components.
    enemy.size = enemyData.textureSize;
    game.world.add(enemy);
  }

  void removeAllEnemies() {
    final enemies = game.world.children.whereType<Enemy>();
    for (var enemy in enemies) {
      enemy.removeFromParent();
    }
  }
}
