import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../common/achievement_manager.dart';
import '../../common/achievement.dart';
import '../../common/achievement_share_service.dart';
import 'menu_style.dart';
import '../style/game_icons.dart';

class AchievementsScreen extends StatelessWidget {
  static const id = 'AchievementsScreen';

  const AchievementsScreen({super.key});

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
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 28),
                      onPressed: () => context.go('/'),
                    ),
                    const Text(
                      'ACHIEVEMENTS',
                      style: TextStyle(
                        fontFamily: 'Audiowide',
                        fontSize: 24,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            blurRadius: 10.0,
                            color: Colors.black,
                            offset: Offset(2.0, 2.0),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Stats Summary
              Consumer<AchievementManager>(
                builder: (context, manager, child) {
                  final completed =
                      manager.achievements.where((a) => a.isCompleted).length;
                  final total = manager.achievements.length;
                  final claimed =
                      manager.achievements.where((a) => a.isClaimed).length;

                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: SmallGlassCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(Icons.emoji_events,
                              '$completed/$total', 'Completed'),
                          Container(
                              width: 1, height: 30, color: Colors.white24),
                          _buildStatItem(
                              Icons.check_circle, '$claimed', 'Claimed'),
                          Container(
                              width: 1, height: 30, color: Colors.white24),
                          _buildStatItem(
                              Icons.star,
                              '${(completed / total * 100).toInt()}%',
                              'Progress'),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // List
              Expanded(
                child: Consumer<AchievementManager>(
                  builder: (context, manager, child) {
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      itemCount: manager.achievements.length,
                      itemBuilder: (context, index) {
                        final achievement = manager.achievements[index];
                        return _buildAchievementCard(
                            context, achievement, manager);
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

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: DinoMenuStyle.accentColor, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Audiowide',
            fontSize: 16,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Game',
            fontSize: 10,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementCard(BuildContext context, Achievement achievement,
      AchievementManager manager) {
    final progress = achievement.progressRatio;
    final isCompleted = achievement.isCompleted;
    final isClaimed = achievement.isClaimed;

    return Padding(
        padding: const EdgeInsets.only(bottom: 10), // Spacing between items
        child: SmallGlassCard(
          padding: const EdgeInsets.all(12),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: isCompleted && !isClaimed
                ? BoxDecoration(
                    border:
                        Border.all(color: DinoMenuStyle.accentColor, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  )
                : null,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  // Icon
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: isCompleted
                          ? LinearGradient(
                              colors: [
                                DinoMenuStyle.accentColor,
                                DinoMenuStyle.accentColor.withOpacity(0.7),
                              ],
                            )
                          : LinearGradient(
                              colors: [
                                Colors.grey.shade700,
                                Colors.grey.shade800,
                              ],
                            ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      GameIcons.getAchievementIcon(achievement.id),
                      color: isCompleted ? Colors.white : Colors.white54,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          achievement.title,
                          style: const TextStyle(
                            fontFamily: 'Audiowide',
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          achievement.description,
                          style: const TextStyle(
                            fontFamily: 'Game',
                            fontSize: 10,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Progress Bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.black26,
                            color: isCompleted
                                ? DinoMenuStyle.accentColor
                                : DinoMenuStyle.primaryColor,
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${achievement.currentProgress} / ${achievement.targetValue} (${(progress * 100).toInt()}%)',
                          style: const TextStyle(
                            fontFamily: 'Game',
                            fontSize: 10,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Action
                  if (isClaimed)
                    Row(
                      children: [
                        // Share button for claimed achievements
                        IconButton(
                          icon: const Icon(Icons.share,
                              color: DinoMenuStyle.accentColor, size: 24),
                          onPressed: () {
                            AchievementShareService.instance
                                .shareAchievement(achievement);
                          },
                        ),
                        const Icon(Icons.check_circle,
                            color: DinoMenuStyle.primaryColor, size: 32),
                      ],
                    )
                  else if (isCompleted)
                    Row(
                      children: [
                        // Share button for completed but unclaimed
                        IconButton(
                          icon: const Icon(Icons.share,
                              color: Colors.white70, size: 24),
                          onPressed: () {
                            AchievementShareService.instance
                                .shareAchievement(achievement);
                          },
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                DinoMenuStyle.accentColor,
                                DinoMenuStyle.accentColor.withOpacity(0.7),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => manager.claimReward(achievement.id),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.monetization_on,
                                        size: 18, color: Colors.white),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${achievement.coinReward}',
                                      style: const TextStyle(
                                        fontFamily: 'Audiowide',
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        const Icon(Icons.monetization_on,
                            color: Colors.white24, size: 20),
                        Text(
                          '${achievement.coinReward}',
                          style: const TextStyle(
                            fontFamily: 'Game',
                            fontSize: 11,
                            color: Colors.white24,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ));
  }
}
