import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../common/player_data.dart';
import '../style/game_icons.dart';
import 'menu_style.dart';
import 'package:go_router/go_router.dart';

/// Home Hub screen with parallax background
class HomeHubScreen extends StatelessWidget {
  const HomeHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Parallax Background Layers
          Positioned.fill(
            child: Image.asset(
              'assets/images/dino/parallax/plx-1.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Image.asset(
              'assets/images/dino/parallax/plx-2.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Image.asset(
              'assets/images/dino/parallax/plx-3.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Image.asset(
              'assets/images/dino/parallax/plx-4.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Image.asset(
              'assets/images/dino/parallax/plx-5.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Image.asset(
              'assets/images/dino/parallax/plx-6.png',
              fit: BoxFit.cover,
            ),
          ),

          // UI Content
          SafeArea(
            child: Stack(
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
                            style: DinoMenuStyle.buttonTextStyle
                                .copyWith(fontSize: 20),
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
                        'DINO RUN',
                        style: TextStyle(
                          fontFamily: 'Audiowide',
                          fontSize: 48,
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
                      const SizedBox(height: 40),

                      // Dino Preview
                      Consumer<PlayerData>(
                        builder: (_, playerData, __) {
                          return Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: DinoMenuStyle.accentColor, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: DinoMenuStyle.accentColor
                                      .withOpacity(0.4),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                Icons.pets,
                                size: 50,
                                color: _getSkinColor(playerData.selectedSkin),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 60),

                      // Play Button
                      GameButton(
                        onPressed: () => context.go('/levels'),
                        label: 'PLAY',
                        icon: Icons.play_arrow_rounded,
                      ),
                    ],
                  ),
                ),

                // Bottom Navigation Bar
                Positioned(
                  bottom: 30,
                  left: 20,
                  right: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavButton(context, 'SKINS', Icons.pets, '/skins'),
                      _buildNavButton(
                          context, 'POWER', Icons.flash_on, '/powerups'),
                      _buildNavButton(context, 'AWARDS', Icons.emoji_events,
                          '/achievements'),
                      _buildNavButton(
                          context, 'BOARD', Icons.leaderboard, '/leaderboard'),
                      _buildNavButton(
                          context, 'SETTINGS', Icons.settings, '/settings'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton(
      BuildContext context, String label, IconData icon, String route) {
    return GestureDetector(
      onTap: () => context.go(route),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.9),
                  Colors.grey.shade300,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 5,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: DinoMenuStyle.primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Audiowide',
              fontSize: 12,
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
        ],
      ),
    );
  }

  Color _getSkinColor(String skinId) {
    return GameIcons.getSkinColor(skinId);
  }
}
