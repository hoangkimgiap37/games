
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart' hide Level;

import '../game/pixel/pixel_game.dart';
import '../style/confetti.dart';

/// This widget defines the entirety of the screen that the player sees when
/// they are playing a level.
///
/// It is a stateful widget because it manages some state of its own,
/// such as whether the game is in a "celebration" state.
class PlayPixelScreen extends StatefulWidget {

  const PlayPixelScreen({super.key});

  @override
  State<PlayPixelScreen> createState() => _PlayPixelScreenState();
}

class _PlayPixelScreenState extends State<PlayPixelScreen> {
  static final _log = Logger('PlaySessionScreen');

  static const _celebrationDuration = Duration(milliseconds: 2000);

  static const _preCelebrationDuration = Duration(milliseconds: 500);

  final bool _duringCelebration = false;

  late DateTime _startOfPlay;

  @override
  void initState() {
    super.initState();
   // Flame.device.setLandscape();

    _startOfPlay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return
      IgnorePointer(
        // Ignore all input during the celebration animation.
        ignoring: _duringCelebration,
        child:
        Scaffold(
          body: Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child:
                    GameWidget<PixelGame>.controlled(
                      // This will dislpay a loading bar until [DinoRun] completes
                      // its onLoad method.
                      loadingBuilder: (conetxt) => const Center(
                        child: SizedBox(
                          width: 200,
                          child: LinearProgressIndicator(),
                        ),
                      ),
                     /* overlayBuilderMap: {
                        MainMenu.id: (_, game) => MainMenu(game),
                        PauseMenu.id: (_, game) => PauseMenu(game),
                        Hud.id: (_, game) => Hud(game),
                        GameOverMenu.id: (_, game) => GameOverMenu(game),
                        SettingsMenu.id: (_, game) => SettingsMenu(game),
                      },*/
                      // By default MainMenu overlay will be active.
                      //initialActiveOverlays: const [MainMenu.id],
                      gameFactory: () => PixelGame(
                        // Use a fixed resolution camera to avoid manually
                        // scaling and handling different screen sizes.
                       /*camera: CameraComponent.withFixedResolution(
                          width: 640,
                          height: 360,
                        )*/
                      ),
                    )
                  ),
                ],
              ),
              // This is the confetti animation that is overlaid on top of the
              // game when the player wins.
              SizedBox.expand(
                child: Visibility(
                  visible: _duringCelebration,
                  child: IgnorePointer(
                    child: Confetti(
                      isStopped: !_duringCelebration,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

}
