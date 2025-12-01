import 'package:jurassic_runner/game/dino_run/dino_run_game.dart';
import 'package:jurassic_runner/game/dino_run/model/level_data.dart';
import 'package:jurassic_runner/game/dino_run/widget/menu_style.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../common/player_data.dart';
import '../../common/audio_manager.dart';
import 'hud.dart';

/// This represents the level complete overlay,
/// displayed when the player completes a level by reaching the required score.
class LevelCompleteMenu extends StatelessWidget {
  static const id = 'LevelCompleteMenu';

  final DinoRunGame game;

  const LevelCompleteMenu(this.game, {super.key});

  void _replayLevel(BuildContext context) {
    // Remove level complete overlay
    game.overlays.remove(LevelCompleteMenu.id);
    // Resume engine first
    game.resumeEngine();
    // Reset game state
    game.reset();
    // Start gameplay again
    game.startGamePlay();
    // Show HUD
    game.overlays.add(Hud.id);
    // Resume background music
    AudioManager.instance.resumeBgm();
  }

  void _navigateToNextLevel(BuildContext context) {
    final currentLevelId = game.levelData.id;
    final nextLevelId = currentLevelId + 1;

    // Ensure game is paused before navigation
    if (!game.paused) {
      game.pauseEngine();
    }

    // Check if there's a next level
    if (nextLevelId <= LevelData.allLevels.length) {
      // Navigate to next level
      context.go('/play/$nextLevelId');
    } else {
      // All levels completed, go back to level select
      context.go('/levels');
    }
  }

  void _goHome(BuildContext context) {
    // Ensure game is paused
    if (!game.paused) {
      game.pauseEngine();
    }
    // Stop background music
    AudioManager.instance.stopBgm();
    // Navigate to level select
    context.go('/levels');
  }

  int _calculateStars(int score, int required) {
    if (score >= required * 2) return 3;
    if (score >= required * 1.5) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final currentLevelId = game.levelData.id;
    final isLastLevel = currentLevelId >= LevelData.allLevels.length;

    return ChangeNotifierProvider.value(
      value: game.playerData,
      child: Center(
        child: GlassCard(
          child: SingleChildScrollView(
            child: Consumer<PlayerData>(
              builder: (context, playerData, child) {
                final stars = _calculateStars(
                  playerData.currentScore,
                  game.levelData.requiredScore,
                );

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Success icon with animation
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.emoji_events,
                        color: Colors.amber,
                        size: 60,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      isLastLevel ? 'All Levels Complete!' : 'Level Complete!',
                      style: DinoMenuStyle.titleStyle.copyWith(fontSize: 40),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      game.levelData.name,
                      style: DinoMenuStyle.bodyTextStyle.copyWith(
                        fontSize: 20,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Score display
                    SmallGlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Score',
                            style: DinoMenuStyle.bodyTextStyle.copyWith(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${playerData.currentScore}',
                            style: DinoMenuStyle.titleStyle.copyWith(
                              fontSize: 36,
                              color: Colors.amber,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.flag,
                                size: 16,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Required: ${game.levelData.requiredScore}',
                                style: DinoMenuStyle.bodyTextStyle.copyWith(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Stars
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        return Icon(
                          index < stars ? Icons.star : Icons.star_border,
                          color: index < stars ? Colors.amber : Colors.white30,
                          size: 40,
                        );
                      }),
                    ),
                    const SizedBox(height: 30),
                    // Buttons
                    GameButton(
                      label: 'Replay',
                      icon: Icons.replay,
                      color: Colors.blue,
                      onPressed: () => _replayLevel(context),
                    ),
                    if (!isLastLevel)
                      GameButton(
                        label: 'Next Level',
                        icon: Icons.arrow_forward,
                        color: DinoMenuStyle.primaryColor,
                        onPressed: () => _navigateToNextLevel(context),
                      )
                    else
                      GameButton(
                        label: 'Level Select',
                        icon: Icons.list,
                        color: DinoMenuStyle.primaryColor,
                        onPressed: () => _goHome(context),
                      ),
                    GameButton(
                      label: 'Home',
                      icon: Icons.home,
                      color: DinoMenuStyle.accentColor,
                      onPressed: () => _goHome(context),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
