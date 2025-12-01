import 'package:basic/game/flappy_birth/flappy_birth_game.dart';
import 'package:flutter/material.dart';

import '../../style/assets.dart';

class GameOverScreen extends StatelessWidget {
  const GameOverScreen({super.key,required this.game});
  final FlappyBirthGame game;
  static const String id = "gameOver";

  @override
  Widget build(BuildContext context) {
    game.pauseEngine();

    return
      Material(
        color: Colors.black38,
        child:
        Center(
            child:
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Score: ${game.birth.score}",
                style: TextStyle(fontSize: 60,fontFamily: "Game",color: Colors.white),),
                Image.asset(Assets.gameOver),
                SizedBox(height: 20,),
                ElevatedButton(onPressed: onRestart,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: Text("Restart",style: TextStyle(fontSize: 20,color: Colors.white),),)
              ],
            )
        ),
        /*onTap: (){
          game.overlays.remove("mainMenu");
          game.resumeEngine();
        },*/
      );
  }

  void onRestart(){
    game.birth.reset();
    game.overlays.remove("gameOver");
    game.resumeEngine();
  }
}
