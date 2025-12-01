
import 'dart:math';

import 'package:basic/game/flappy_birth/pipe_position.dart';
import 'package:flame/components.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';

import '../../../style/assets.dart';
import '../config.dart';
import '../flappy_birth_game.dart';
import 'pipe.dart';


class PipeGroup extends PositionComponent with HasGameReference<FlappyBirthGame>{
  PipeGroup();

  final random = Random();

  @override
  Future<void> onLoad() async {
    position.x = game.size.x;

    final heightMinusGround = game.size.y - Config.groundHeight;
    final spacing = 100 + random.nextDouble() * (heightMinusGround/4);
    final centerY = spacing + random.nextDouble() * (heightMinusGround - spacing);
    addAll([
      Pipe(height: centerY - spacing/2, pipePosition: PipePosition.top),
      Pipe(height: heightMinusGround - (centerY + spacing/2), pipePosition: PipePosition.bottom)
    ]);
  }


  @override
  void update(double dt) {
    super.update(dt);
    position.x -= Config.gameSpeed * dt;
    if(position.x < -10){
      removeFromParent();
      debugPrint("Removed");
      updateScore();
    }

    if(game.isHit){
      removeFromParent();
      game.isHit = false;
    }

  }

  void updateScore() {
    game.birth.score += 1;
    FlameAudio.play(Assets.point);
  }


}