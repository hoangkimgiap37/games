import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../common/leaderboard_service.dart';
import '../../common/leaderboard_entry.dart';
import '../../common/player_data.dart';
import 'menu_style.dart';

/// Simplified Leaderboard Screen for Dino Run
/// Shows only global high scores - simple and clean
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final LeaderboardService _leaderboardService = LeaderboardService.instance;

  List<LeaderboardEntry> _scores = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    setState(() => _isLoading = true);

    // Load only global high scores
    final scores = await _leaderboardService.getTopScores(limit: 100);

    setState(() {
      _scores = scores;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final playerData = context.watch<PlayerData>();
    final currentUserId = _leaderboardService.currentUserId;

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
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 28),
                      onPressed: () => context.go('/'),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'LEADERBOARD',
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
                    const Spacer(),
                    // Trophy icon
                    const Icon(
                      Icons.emoji_events,
                      color: Color(0xFFFFD700),
                      size: 32,
                    ),
                  ],
                ),
              ),

              // Leaderboard List
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: DinoMenuStyle.accentColor,
                        ),
                      )
                    : _buildLeaderboardList(
                        _scores,
                        currentUserId,
                        playerData.playerName,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderboardList(
    List<LeaderboardEntry> entries,
    String? currentUserId,
    String currentPlayerName,
  ) {
    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.leaderboard,
              size: 80,
              color: Colors.white.withOpacity(0.3),
            ),
            const SizedBox(height: 24),
            Text(
              'No Scores Yet',
              style: TextStyle(
                fontFamily: 'Audiowide',
                fontSize: 20,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Play the game to set a high score!',
              style: TextStyle(
                fontFamily: 'Game',
                fontSize: 14,
                color: Colors.white.withOpacity(0.5),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLeaderboard,
      color: DinoMenuStyle.accentColor,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          final rank = index + 1;
          final isCurrentPlayer = entry.playerId == currentUserId;

          return _buildLeaderboardCard(entry, rank, isCurrentPlayer);
        },
      ),
    );
  }

  Widget _buildLeaderboardCard(
    LeaderboardEntry entry,
    int rank,
    bool isCurrentPlayer,
  ) {
    // Medal colors for top 3
    String? medal;
    Color? medalColor;

    if (rank == 1) {
      medal = '🥇';
      medalColor = const Color(0xFFFFD700); // Gold
    } else if (rank == 2) {
      medal = '🥈';
      medalColor = const Color(0xFFC0C0C0); // Silver
    } else if (rank == 3) {
      medal = '🥉';
      medalColor = const Color(0xFFCD7F32); // Bronze
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: isCurrentPlayer
              ? DinoMenuStyle.accentColor.withOpacity(0.2)
              : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: isCurrentPlayer
              ? Border.all(color: DinoMenuStyle.accentColor, width: 2)
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Rank/Medal
            SizedBox(
              width: 50,
              child: medal != null
                  ? Text(
                      medal,
                      style: const TextStyle(fontSize: 28),
                      textAlign: TextAlign.center,
                    )
                  : Text(
                      '#$rank',
                      style: TextStyle(
                        fontFamily: 'Audiowide',
                        fontSize: 18,
                        color: Colors.white.withOpacity(0.7),
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
            ),

            const SizedBox(width: 16),

            // Player Name
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          entry.playerName,
                          style: TextStyle(
                            fontFamily: 'Audiowide',
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: isCurrentPlayer
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isCurrentPlayer) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: DinoMenuStyle.accentColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'YOU',
                            style: TextStyle(
                              fontFamily: 'Audiowide',
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 16),

            // Score
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    medalColor ?? DinoMenuStyle.accentColor,
                    (medalColor ?? DinoMenuStyle.accentColor).withOpacity(0.7),
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: (medalColor ?? DinoMenuStyle.accentColor)
                        .withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '${entry.score}',
                style: const TextStyle(
                  fontFamily: 'Audiowide',
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
