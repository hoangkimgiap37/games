import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'leaderboard_entry.dart';

/// Time range for leaderboard filtering
enum TimeRange {
  allTime,
  weekly,
  monthly,
}

class LeaderboardService {
  static final LeaderboardService instance = LeaderboardService._();
  LeaderboardService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  /// Submit a score to the leaderboard
  Future<void> submitScore({
    required String playerName,
    required int score,
    int? levelId,
  }) async {
    try {
      // Check if Firebase is initialized
      if (Firebase.apps.isEmpty) {
        debugPrint('Firebase not initialized, skipping leaderboard submission');
        return;
      }

      final userId = currentUserId;
      if (userId == null) {
        debugPrint('User not authenticated, skipping leaderboard submission');
        return;
      }

      // Create a unique document ID combining userId and levelId
      final docId =
          levelId != null ? '${userId}_level_$levelId' : '${userId}_global';

      final entry = LeaderboardEntry(
        playerId: userId,
        playerName: playerName,
        score: score,
        levelId: levelId,
        timestamp: DateTime.now(),
      );

      // Only update if this score is higher than existing score
      final existingDoc =
          await _firestore.collection('leaderboard').doc(docId).get();

      if (existingDoc.exists) {
        final existingScore = existingDoc.data()?['score'] ?? 0;
        if (score <= existingScore) {
          debugPrint('Score not higher than existing, skipping update');
          return;
        }
      }

      await _firestore
          .collection('leaderboard')
          .doc(docId)
          .set(entry.toFirestore(), SetOptions(merge: true));

      debugPrint('Score submitted to leaderboard: $score');
    } catch (e) {
      debugPrint('Failed to submit score to leaderboard: $e');
    }
  }

  /// Get top scores from the leaderboard
  Future<List<LeaderboardEntry>> getTopScores({
    int limit = 100,
    int? levelId,
    TimeRange timeRange = TimeRange.allTime,
  }) async {
    try {
      if (Firebase.apps.isEmpty) {
        debugPrint('Firebase not initialized');
        return [];
      }

      Query query = _firestore.collection('leaderboard');

      // Filter by level if specified
      if (levelId != null) {
        query = query.where('levelId', isEqualTo: levelId);
      } else {
        // Global leaderboard - only entries without levelId
        query = query.where('levelId', isNull: true);
      }

      // Filter by time range
      if (timeRange != TimeRange.allTime) {
        final now = DateTime.now();
        DateTime startDate;

        if (timeRange == TimeRange.weekly) {
          startDate = now.subtract(const Duration(days: 7));
        } else {
          // monthly
          startDate = now.subtract(const Duration(days: 30));
        }

        query = query.where('timestamp',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
      }

      // Order by score descending and limit results
      query = query.orderBy('score', descending: true).limit(limit);

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => LeaderboardEntry.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Failed to get top scores: $e');
      return [];
    }
  }

  /// Get player's rank in the leaderboard
  Future<int?> getPlayerRank({int? levelId}) async {
    try {
      if (Firebase.apps.isEmpty || currentUserId == null) {
        return null;
      }

      final allScores = await getTopScores(limit: 1000, levelId: levelId);
      final playerIndex = allScores.indexWhere(
        (entry) => entry.playerId == currentUserId,
      );

      return playerIndex >= 0 ? playerIndex + 1 : null;
    } catch (e) {
      debugPrint('Failed to get player rank: $e');
      return null;
    }
  }

  /// Get player's best score
  Future<LeaderboardEntry?> getPlayerScore({int? levelId}) async {
    try {
      if (Firebase.apps.isEmpty || currentUserId == null) {
        return null;
      }

      final docId = levelId != null
          ? '${currentUserId}_level_$levelId'
          : '${currentUserId}_global';

      final doc = await _firestore.collection('leaderboard').doc(docId).get();

      if (!doc.exists) return null;

      return LeaderboardEntry.fromFirestore(doc);
    } catch (e) {
      debugPrint('Failed to get player score: $e');
      return null;
    }
  }

  /// Get top scores from friends only
  Future<List<LeaderboardEntry>> getFriendsTopScores({
    required List<String> friendIds,
    int limit = 100,
    int? levelId,
    TimeRange timeRange = TimeRange.allTime,
  }) async {
    try {
      if (Firebase.apps.isEmpty || friendIds.isEmpty) {
        return [];
      }

      // Firestore 'in' query supports max 10 items, so we need to batch
      final List<LeaderboardEntry> allEntries = [];

      // Process friends in batches of 10
      for (int i = 0; i < friendIds.length; i += 10) {
        final batch = friendIds.skip(i).take(10).toList();

        // Build query for this batch
        Query query = _firestore.collection('leaderboard');

        // Filter by friend IDs in this batch
        query = query.where(FieldPath.documentId,
            whereIn: batch.map((id) {
              return levelId != null ? '${id}_level_$levelId' : '${id}_global';
            }).toList());

        // Filter by time range
        if (timeRange != TimeRange.allTime) {
          final now = DateTime.now();
          DateTime startDate;

          if (timeRange == TimeRange.weekly) {
            startDate = now.subtract(const Duration(days: 7));
          } else {
            startDate = now.subtract(const Duration(days: 30));
          }

          query = query.where('timestamp',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
        }

        final snapshot = await query.get();
        allEntries.addAll(
          snapshot.docs.map((doc) => LeaderboardEntry.fromFirestore(doc)),
        );
      }

      // Sort by score and limit
      allEntries.sort((a, b) => b.score.compareTo(a.score));
      return allEntries.take(limit).toList();
    } catch (e) {
      debugPrint('Failed to get friends top scores: $e');
      return [];
    }
  }
}
