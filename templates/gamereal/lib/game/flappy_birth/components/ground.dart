import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flame/parallax.dart';

import '../../../style/assets.dart';
import '../config.dart';
import '../flappy_birth_game.dart';

class Ground extends ParallaxComponent<FlappyBirthGame> {
  Ground();

  @override
  Future<void> onLoad() async {
    final ground = await Flame.images.load(Assets.ground);
    parallax =
        Parallax([ParallaxLayer(ParallaxImage(ground, fill: LayerFill.none))]);

    add(RectangleHitbox(
        position: Vector2(0, game.size.y - Config.groundHeight),
        size: Vector2(game.size.x, Config.groundHeight)));
    super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);
    parallax?.baseVelocity.x = Config.gameSpeed;
  }
}
