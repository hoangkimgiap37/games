import 'package:basic/game/flappy_birth/flappy_birth_game.dart';
import 'package:flutter/material.dart';

import '../../style/assets.dart';

class MainMenuFlappyBirthScreen extends StatelessWidget {
  const MainMenuFlappyBirthScreen({super.key,required this.game});
  final FlappyBirthGame game;
  static const String id = "mainMenu";

  @override
  Widget build(BuildContext context) {
    game.pauseEngine();

    return Scaffold(
      body:
      GestureDetector(
        child:
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
              image: DecorationImage(
                  image: AssetImage(Assets.menu),
                  fit: BoxFit.cover
              )
          ),
          child: Image.asset(Assets.message),
        ),
        onTap: (){
          game.overlays.remove("mainMenu");
          game.resumeEngine();
        },
      ),
    );
  }
}
