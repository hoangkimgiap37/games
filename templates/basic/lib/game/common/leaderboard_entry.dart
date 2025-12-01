import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a single entry in the leaderboard
class LeaderboardEntry {
  final String playerId;
  final String playerName;
  final int score;
  final int? levelId; // null for global leaderboard
  final DateTime timestamp;

  LeaderboardEntry({
    required this.playerId,
    required this.playerName,
    required this.score,
    this.levelId,
    required this.timestamp,
  });

  /// Create from Firestore document
  factory LeaderboardEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LeaderboardEntry(
      playerId: doc.id,
      playerName: data['playerName'] ?? 'Unknown',
      score: data['score'] ?? 0,
      levelId: data['levelId'],
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'playerName': playerName,
      'score': score,
      'levelId': levelId,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
