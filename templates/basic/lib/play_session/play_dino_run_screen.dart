import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:jurassic_runner/game/dino_run/dino_run_game.dart';
import 'package:jurassic_runner/game/dino_run/model/level_data.dart';
import 'package:logging/logging.dart' hide Level;
import 'package:provider/provider.dart';

import '../settings/settings.dart';
import '../game/common/achievement_manager.dart';
import '../game/dino_run/widget/game_over_menu.dart';
import '../game/dino_run/widget/hud.dart';
import '../game/dino_run/widget/level_complete_menu.dart';
import '../game/dino_run/widget/main_menu.dart';
import '../game/dino_run/widget/pause_menu.dart';
import '../game/dino_run/widget/settings_menu.dart';
import '../style/confetti.dart';

/// This widget defines the entirety of the screen that the player sees when
/// they are playing a level.
///
/// It is a stateful widget because it manages some state of its own,
/// such as whether the game is in a "celebration" state.
class PlayDinoRunScreen extends StatefulWidget {
  final int levelId;
  final bool showMainMenu; // true = show menu, false = start game

  const PlayDinoRunScreen({
    super.key,
    this.levelId = 1,
    this.showMainMenu = true,
  });

  @override
  State<PlayDinoRunScreen> createState() => _PlayDinoRunScreenState();
}

class _PlayDinoRunScreenState extends State<PlayDinoRunScreen> {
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
    return IgnorePointer(
      // Ignore all input during the celebration animation.
      ignoring: _duringCelebration,
      child: Scaffold(
        body: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                    child: GameWidget<DinoRunGame>.controlled(
                  // This will dislpay a loading bar until [DinoRun] completes
                  // its onLoad method.
                  loadingBuilder: (context) => const Center(
                    child: SizedBox(
                      width: 200,
                      child: LinearProgressIndicator(
                        color: Color(0xFF4CAF50), // Jungle Green
                        backgroundColor: Color(0xFF212121), // Dark Grey
                      ),
                    ),
                  ),
                  overlayBuilderMap: {
                    MainMenu.id: (_, game) => MainMenu(game),
                    PauseMenu.id: (_, game) => PauseMenu(game),
                    Hud.id: (_, game) => Hud(game),
                    GameOverMenu.id: (_, game) => GameOverMenu(game),
                    SettingsMenu.id: (_, game) => SettingsMenu(game),
                    LevelCompleteMenu.id: (_, game) => LevelCompleteMenu(game),
                  },
                  // Show MainMenu for home screen, Hud for gameplay
                  initialActiveOverlays: widget.showMainMenu
                      ? const [MainMenu.id]
                      : const [Hud.id],
                  gameFactory: () {
                    final game = DinoRunGame(
                      levelData: LevelData.getLevelById(widget.levelId),
                      achievementManager: context.read<AchievementManager>(),
                      settings: context.read<SettingsController>(),
                      // Use a fixed resolution camera to avoid manually
                      // scaling and handling different screen sizes.
                      camera: CameraComponent.withFixedResolution(
                        width: 360,
                        height: 180,
                      ),
                    );

                    // Auto-start gameplay if not showing main menu
                    if (!widget.showMainMenu) {
                      // Schedule startGamePlay to run after onLoad completes
                      game.onLoad().then((_) => game.startGamePlay());
                    }

                    return game;
                  },
                )),
                /*Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: MyButton(
                      onPressed: () => GoRouter.of(context).go('/play'),
                      child: const Text('Back'),
                    ),
                  ),*/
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
