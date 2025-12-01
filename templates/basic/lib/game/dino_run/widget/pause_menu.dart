import 'package:jurassic_runner/game/dino_run/dino_run_game.dart';
import 'package:jurassic_runner/game/dino_run/widget/menu_style.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../common/audio_manager.dart';
import '../../common/player_data.dart';
import 'hud.dart';
import 'main_menu.dart';

// This represents the pause menu overlay.
class PauseMenu extends StatelessWidget {
  // An unique identified for this overlay.
  static const id = 'PauseMenu';

  // Reference to parent game.
  final DinoRunGame game;

  const PauseMenu(this.game, {super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: game.playerData,
      child: Center(
        child: GlassCard(
          opacity: 0.6,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'PAUSED',
                  style: TextStyle(
                    fontFamily: 'Audiowide',
                    fontSize: 32,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 10.0,
                        color: Colors.black,
                        offset: Offset(2.0, 2.0),
                      ),
                      Shadow(
                        blurRadius: 20.0,
                        color: DinoMenuStyle.primaryColor,
                        offset: Offset(0.0, 0.0),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Selector<PlayerData, int>(
                  selector: (_, playerData) => playerData.currentScore,
                  builder: (_, score, __) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Score: ',
                          style: DinoMenuStyle.bodyTextStyle
                              .copyWith(fontSize: 14),
                        ),
                        Text(
                          '$score',
                          style: const TextStyle(
                            fontFamily: 'Audiowide',
                            fontSize: 22,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                blurRadius: 2.0,
                                color: Colors.black,
                                offset: Offset(1.0, 1.0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                _CompactButton(
                  label: 'Resume',
                  icon: Icons.play_arrow_rounded,
                  color: const Color(0xFF4CAF50),
                  onPressed: () {
                    game.overlays.remove(PauseMenu.id);
                    game.overlays.add(Hud.id);
                    game.resumeEngine();
                    AudioManager.instance.resumeBgm();
                  },
                ),
                const SizedBox(height: 12),
                _CompactButton(
                  label: 'Restart',
                  icon: Icons.replay_rounded,
                  color: const Color(0xFFFF9800),
                  onPressed: () {
                    game.overlays.remove(PauseMenu.id);
                    game.reset();
                    game.startGamePlay();
                    game.overlays.add(Hud.id);
                    game.resumeEngine();
                    AudioManager.instance.resumeBgm();
                  },
                ),
                const SizedBox(height: 12),
                _CompactButton(
                  label: 'Settings',
                  icon: Icons.settings,
                  color: const Color(0xFF2196F3),
                  onPressed: () {
                    game.overlays.remove(PauseMenu.id);
                    game.overlays.add('SettingsMenu');
                  },
                ),
                const SizedBox(height: 12),
                _CompactButton(
                  label: 'Exit',
                  icon: Icons.exit_to_app_rounded,
                  color: const Color(0xFFF44336),
                  onPressed: () {
                    // Remove pause overlay
                    game.overlays.remove(PauseMenu.id);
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

// Compact button widget for Pause Menu
class _CompactButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  final Color color;
  final IconData icon;

  const _CompactButton({
    required this.onPressed,
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200, // Reduced from 250
      height: 48, // Reduced from 60
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color,
            color.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12), // Reduced from 16
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 22), // Reduced from 28
                const SizedBox(width: 8), // Reduced from 12
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Audiowide',
                    fontSize: 18, // Reduced from 24
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 2.0,
                        color: Colors.black,
                        offset: Offset(1.0, 1.0),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
