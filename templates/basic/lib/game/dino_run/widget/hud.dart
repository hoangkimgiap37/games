import 'package:jurassic_runner/game/dino_run/widget/menu_style.dart';
import 'package:jurassic_runner/game/dino_run/widget/pause_menu.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dino_run_game.dart';
import '../../common/audio_manager.dart';
import '../../common/player_data.dart';

// This represents the head up display in game.
// It consists of, current score, high score,
// a pause button and number of remaining lives.
class Hud extends StatelessWidget {
  // An unique identified for this overlay.
  static const id = 'Hud';

  // Reference to parent game.
  final DinoRunGame game;

  const Hud(this.game, {super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: game.playerData,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left: Consolidated Status Card
                  SmallGlassCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    borderRadius: BorderRadius.circular(16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Lives
                        Selector<PlayerData, int>(
                          selector: (_, playerData) => playerData.lives,
                          builder: (_, lives, __) {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(5, (index) {
                                return Icon(
                                  index < lives
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: const Color(0xFFFF5252),
                                  size: 20,
                                );
                              }),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        // Divider
                        Container(
                          width: 1,
                          height: 16,
                          color: Colors.white24,
                        ),
                        const SizedBox(width: 12),
                        // Score
                        Selector<PlayerData, int>(
                          selector: (_, playerData) => playerData.currentScore,
                          builder: (_, score, __) {
                            return Text(
                              '$score',
                              style: const TextStyle(
                                fontFamily: 'Audiowide',
                                fontSize: 20,
                                color: Colors.white,
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        // Divider
                        Container(
                          width: 1,
                          height: 16,
                          color: Colors.white24,
                        ),
                        const SizedBox(width: 12),
                        // Coins
                        Selector<PlayerData, int>(
                          selector: (_, playerData) => playerData.coinCount,
                          builder: (_, coinCount, __) {
                            return Row(
                              children: [
                                const Icon(Icons.monetization_on,
                                    color: Color(0xFFFFD700), size: 18),
                                const SizedBox(width: 4),
                                Text(
                                  '$coinCount',
                                  style: const TextStyle(
                                    fontFamily: 'Audiowide',
                                    fontSize: 18,
                                    color: Color(0xFFFFD700),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Center: Level Progress Bar
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Selector<PlayerData, int>(
                        selector: (_, playerData) => playerData.currentScore,
                        builder: (_, currentScore, __) {
                          // Calculate progress (0.0 to 1.0)
                          // Assuming level length is roughly based on required score
                          // This is a simplification; ideally we'd track distance
                          final requiredScore = game.levelData.requiredScore;
                          final progress =
                              (currentScore / requiredScore).clamp(0.0, 1.0);

                          return Center(
                            // Center vertically
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                return Stack(
                                  clipBehavior: Clip.none,
                                  alignment: Alignment.centerLeft,
                                  children: [
                                    // Background Track
                                    Container(
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(
                                            0.4), // Reduced opacity
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                            color: Colors.white24, width: 1),
                                      ),
                                    ),
                                    // Progress Fill
                                    Container(
                                      width: constraints.maxWidth * progress,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFF4CAF50),
                                            Color(0xFF8BC34A)
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                        boxShadow: [
                                          // Add glow
                                          BoxShadow(
                                            color: const Color(0xFF4CAF50)
                                                .withOpacity(0.6),
                                            blurRadius: 8,
                                            offset: const Offset(0, 0),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Dino Head Indicator
                                    Positioned(
                                      left: (constraints.maxWidth * progress) -
                                          12,
                                      top: -8,
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  Colors.black.withOpacity(0.3),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(Icons.pets,
                                            size: 14, color: Color(0xFF4CAF50)),
                                      ),
                                    ),
                                    // Flag at end
                                    const Positioned(
                                      right: -4,
                                      top: -12, // Adjusted position
                                      child: Icon(Icons.flag,
                                          color: Colors.white,
                                          size: 24), // Larger size
                                    ),
                                  ],
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Right: Pause Button
                  SmallGlassCard(
                    padding: EdgeInsets.zero,
                    borderRadius: BorderRadius.circular(24),
                    child: IconButton(
                      iconSize: 28,
                      icon:
                          const Icon(Icons.pause_rounded, color: Colors.white),
                      onPressed: () {
                        game.overlays.remove(Hud.id);
                        game.overlays.add(PauseMenu.id);
                        game.pauseEngine();
                        AudioManager.instance.pauseBgm();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
