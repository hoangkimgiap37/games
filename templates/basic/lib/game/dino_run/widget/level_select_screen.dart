import 'package:jurassic_runner/game/dino_run/model/level_data.dart';
import 'package:jurassic_runner/game/dino_run/widget/menu_style.dart';
import 'package:jurassic_runner/game/dino_run/style/game_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../common/player_data.dart';

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              DinoMenuStyle.primaryColor,
              DinoMenuStyle.primaryColor.withOpacity(0.7),
              DinoMenuStyle.secondaryColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 32),
                      onPressed: () => context.go('/'),
                    ),
                    Text(
                      'SELECT LEVEL',
                      style: DinoMenuStyle.titleStyle.copyWith(fontSize: 28),
                    ),
                    Consumer<PlayerData>(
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
                  ],
                ),
              ),

              // Level Grid
              Expanded(
                child: Consumer<PlayerData>(
                  builder: (context, playerData, child) {
                    return GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3, // 3 columns for landscape
                        childAspectRatio: 2.0, // Shorter cards
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: LevelData.allLevels.length,
                      itemBuilder: (context, index) {
                        final level = LevelData.allLevels[index];
                        final isUnlocked = playerData.isLevelUnlocked(level.id);
                        final highScore =
                            playerData.levelHighScores[level.id] ?? 0;

                        return _LevelCard(
                          level: level,
                          isUnlocked: isUnlocked,
                          highScore: highScore,
                          onTap: isUnlocked
                              ? () {
                                  playerData.currentLevel = level.id;
                                  context.go('/play/${level.id}');
                                }
                              : null,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final LevelData level;
  final bool isUnlocked;
  final int highScore;
  final VoidCallback? onTap;

  const _LevelCard({
    required this.level,
    required this.isUnlocked,
    required this.highScore,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SmallGlassCard(
        padding: const EdgeInsets.all(8),
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Level Number Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    gradient: isUnlocked
                        ? GameIcons.getLevelGradient(level.id)
                        : LinearGradient(
                            colors: [Colors.grey, Colors.grey.shade700],
                          ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'LV ${level.id}',
                    style: const TextStyle(
                      fontFamily: 'Audiowide',
                      fontSize: 12, // Increased from 10
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Level Name & Score
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.name,
                        style: const TextStyle(
                          fontFamily: 'Audiowide',
                          fontSize: 14, // Increased from 12
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      if (isUnlocked)
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: DinoMenuStyle.accentColor, size: 12),
                            const SizedBox(width: 3),
                            Text(
                              '$highScore',
                              style: const TextStyle(
                                fontFamily: 'Game',
                                fontSize: 12, // Increased from 11
                                color: DinoMenuStyle.accentColor,
                              ),
                            ),
                          ],
                        )
                      else
                        Row(
                          children: [
                            const Icon(Icons.lock,
                                color: Colors.white54, size: 12),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                'Score ${level.requiredScore}',
                                style: const TextStyle(
                                  fontFamily: 'Game',
                                  fontSize: 11, // Increased from 10
                                  color: Colors.white54,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),

            // Lock Overlay
            if (!isUnlocked)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.lock,
                      size: 24,
                      color: Colors.white38,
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
