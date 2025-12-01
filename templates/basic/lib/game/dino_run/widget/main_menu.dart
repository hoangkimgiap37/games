import 'package:jurassic_runner/game/dino_run/dino_run_game.dart';
import 'package:jurassic_runner/game/dino_run/widget/menu_style.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../common/player_data.dart';
import '../style/game_icons.dart';
import 'hud.dart';

// This represents the main menu overlay - now serving as the Home Hub
class MainMenu extends StatelessWidget {
  // An unique identified for this overlay.
  static const id = 'MainMenu';

  // Reference to parent game.
  final DinoRunGame game;

  const MainMenu(this.game, {super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Header: Coins
        Positioned(
          top: 16,
          right: 16,
          child: Consumer<PlayerData>(
            builder: (_, playerData, __) => SmallGlassCard(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on,
                      color: DinoMenuStyle.accentColor, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    '${playerData.totalCoins}',
                    style: DinoMenuStyle.buttonTextStyle.copyWith(fontSize: 20),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Main Content
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title
              const Text(
                'JURASSIC RUNNER',
                style: TextStyle(
                  fontFamily: 'Audiowide',
                  fontSize: 42, // Slightly smaller
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black45,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20), // Reduced from 40

              // Dino Preview
              Consumer<PlayerData>(
                builder: (_, playerData, __) {
                  return Container(
                    width: 80, // Smaller
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: DinoMenuStyle.accentColor, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color:
                              DinoMenuStyle.accentColor.withValues(alpha: 0.4),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.pets,
                        size: 40, // Smaller
                        color: _getSkinColor(playerData.selectedSkin),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 30), // Reduced from 60

              // Play Button
              Consumer<PlayerData>(
                builder: (context, playerData, _) {
                  return GameButton(
                    onPressed: () {
                      // Start game immediately with current level
                      game.overlays.remove(MainMenu.id);
                      game.overlays.add(Hud.id);
                      game.startGamePlay();
                    },
                    label: 'PLAY',
                    icon: Icons.play_arrow_rounded,
                  );
                },
              ),

              const SizedBox(
                  height: 100), // Add space to push content up from bottom
            ],
          ),
        ),

        // Bottom Navigation Bar
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavButton(
                  context, 'LEVELS', Icons.format_list_numbered, '/levels'),
              _buildNavButton(context, 'SHOP', Icons.store, '/skins'),
              _buildNavButton(
                  context, 'AWARDS', Icons.emoji_events, '/achievements'),
              _buildNavButton(
                  context, 'BOARD', Icons.leaderboard, '/leaderboard'),
              _buildNavButton(context, 'SETTINGS', Icons.settings, '/settings'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNavButton(
      BuildContext context, String label, IconData icon, String route) {
    // Define color scheme for each button
    Color getButtonColor() {
      switch (label) {
        case 'LEVELS':
          return const Color(0xFF9C27B0); // Purple
        case 'SHOP':
          return const Color(0xFFE91E63); // Pink (merged from Skins)
        case 'AWARDS':
          return const Color(0xFFFFD700); // Gold
        case 'BOARD':
          return const Color(0xFF00BCD4); // Cyan
        case 'SETTINGS':
          return const Color(0xFF42A5F5); // Blue
        default:
          return Colors.white;
      }
    }

    final buttonColor = getButtonColor();

    return GestureDetector(
      onTap: () => context.go(route),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  buttonColor,
                  buttonColor.withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: buttonColor.withValues(alpha: 0.5),
                  blurRadius: 12,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Audiowide',
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Colors.black,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getSkinColor(String skinId) {
    return GameIcons.getSkinColor(skinId);
  }
}
