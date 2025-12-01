import 'dart:async';

import 'package:basic/game/pixel/pixel_game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../style/assets.dart';


class JumpButton extends SpriteComponent
    with HasGameReference<PixelGame> , TapCallbacks{
  JumpButton();

  int margin = 32;
  int buttonSize = 64;

  @override
  FutureOr<void> onLoad() {
    //debugMode = true;
    sprite = Sprite(game.images.fromCache(PixelAssets.hudJumpButton));
    position = Vector2(
      game.size.y - margin - buttonSize,
      game.size.x - margin - buttonSize,
    );
    priority = 10;
    return super.onLoad();
  }

  @override
  void onTapDown(TapDownEvent event) {
    game.player.hasJumped = true;
    super.onTapDown(event);
  }


  @override
  void onTapUp(TapUpEvent event) {
    game.player.hasJumped = false;
    super.onTapUp(event);
  }

}