import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/parallax.dart';
import 'package:jurassic_runner/game/dino_run/dino_run_game.dart';

import '../style/assets.dart';
import '../style/background_theme.dart';

class Background extends ParallaxComponent<DinoRunGame> {
  final BackgroundTheme theme;

  Background({this.theme = BackgroundTheme.forest});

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
      filterQuality: FilterQuality.low,
    );

    parallax = parallaxList;
  }

  @override
  void render(Canvas canvas) {
    final themeData = BackgroundThemeData.themes[theme]!;
    if (themeData.colorFilter != null) {
      canvas.saveLayer(null, Paint()..colorFilter = themeData.colorFilter);
      super.render(canvas);
      canvas.restore();
    } else {
      super.render(canvas);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    parallax?.baseVelocity = Vector2(10 * game.gameSpeed, 0);
  }
}
