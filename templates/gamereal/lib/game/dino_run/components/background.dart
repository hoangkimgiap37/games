import 'package:basic/game/dino_run/dino_run_game.dart';
import 'package:flame/components.dart';
import 'package:flame/parallax.dart';

import '../style/assets.dart';

class Background extends ParallaxComponent<DinoRunGame> {
  Background();

  @override
  Future<void> onLoad() async {
    final parallaxList = await game.loadParallax(
      [
        ParallaxImageData(DinoAssets.plx1),
        ParallaxImageData(DinoAssets.plx2),
        ParallaxImageData(DinoAssets.plx3),
        ParallaxImageData(DinoAssets.plx4),
        ParallaxImageData(DinoAssets.plx5),
        ParallaxImageData(DinoAssets.plx6),
      ],
      baseVelocity: Vector2(10, 0),
      velocityMultiplierDelta: Vector2(1.4, 0),
    );
    parallax = parallaxList;
  }
}
