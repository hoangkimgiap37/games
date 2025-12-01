import 'package:jurassic_runner/game/dino_run/dino_run_game.dart';
import 'package:jurassic_runner/game/dino_run/widget/menu_style.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../common/audio_manager.dart';
import '../../common/player_data.dart';
import 'hud.dart';
import 'main_menu.dart';

// This represents the game over overlay,
// displayed with dino runs out of lives.
class GameOverMenu extends StatelessWidget {
  // An unique identified for this overlay.
  static const id = 'GameOverMenu';

  // Reference to parent game.
  final DinoRunGame game;

  const GameOverMenu(this.game, {super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: game.playerData,
      child: Center(
        child: GlassCard(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Game Over',
                  style: DinoMenuStyle.titleStyle,
                ),
                const SizedBox(height: 10),
                Selector<PlayerData, int>(
                  selector: (_, playerData) => playerData.currentScore,
                  builder: (_, score, __) {
                    return Text(
                      'Score: $score',
                      style: DinoMenuStyle.bodyTextStyle.copyWith(fontSize: 30),
                    );
                  },
                ),
                const SizedBox(height: 20),
                GameButton(
                  label: 'Restart',
                  icon: Icons.replay_rounded,
                  onPressed: () {
                    game.overlays.remove(GameOverMenu.id);
                    game.overlays.add(Hud.id);
                    game.resumeEngine();
                    game.reset();
                    game.startGamePlay();
                    AudioManager.instance.resumeBgm();
                  },
                ),
                GameButton(
                  label: 'Exit',
                  icon: Icons.exit_to_app_rounded,
                  color: DinoMenuStyle.accentColor,
                  onPressed: () {
                    // Remove game over overlay
                    game.overlays.remove(GameOverMenu.id);
                    // Resume engine first to allow reset to work properly
                    game.resumeEngine();
                    // Reset game state completely
                    game.reset();
                    // Stop background music
                    AudioManager.instance.stopBgm();
                    // Show main menu instead of navigating away
                    game.overlays.add(MainMenu.id);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
