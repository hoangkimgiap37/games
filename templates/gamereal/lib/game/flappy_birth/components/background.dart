
import 'package:flame/components.dart';
import 'package:flame/flame.dart';

import '../../../style/assets.dart';
import '../flappy_birth_game.dart';

class Background extends SpriteComponent with HasGameReference<FlappyBirthGame>{
  Background();

  @override
  Future<void> onLoad() async {
    final background = await Flame.images.load(Assets.backgorund);
    size = game.size;
    sprite = Sprite(background);
  }

}