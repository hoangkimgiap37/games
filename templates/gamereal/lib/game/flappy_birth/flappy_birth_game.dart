
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/text.dart';

import 'components/background.dart';
import 'components/birth.dart';
import 'components/ground.dart';
import 'components/pipe_group.dart';
import 'config.dart';
/// This widget defines the game UI itself, without things like the settings
/// button or the back button.
class FlappyBirthGame extends FlameGame with TapDetector, HasCollisionDetection {

  late Birth birth;
  late TextComponent score;
  Timer interval = Timer(Config.pipeInterval, repeat: true);
  bool isHit = false;

  @override
  Future<void> onLoad() async {
    addAll([
      Background(),
      Ground(),
      birth = Birth(),
      score =   buildScore(),
      PipeGroup()
    ]);
    interval.onTick = ()=> add(PipeGroup());
  }


  @override
  void update(double dt) {
    super.update(dt);
    interval.update(dt);
    score.text = "Score: ${birth.score}";
  }


  @override
  void onTap(){
    super.onTap();
    birth.fly();
  }

  TextComponent buildScore() {
    return TextComponent(
      text: "Score: 0",
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.bold,
          fontFamily: "Game"
        )
      ),
      anchor: Anchor.center,
      position: Vector2(size.x/2,size.y/2 * 0.2)
    );
  }

}
