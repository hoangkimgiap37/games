import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Service for managing friends
class FriendsService {
  static final FriendsService instance = FriendsService._();
  FriendsService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  /// Add a friend
  Future<bool> addFriend(String friendId, String friendName) async {
    try {
      if (Firebase.apps.isEmpty || currentUserId == null) {
        debugPrint(
            'Cannot add friend: Firebase not initialized or user not authenticated');
        return false;
      }

      if (friendId == currentUserId) {
        debugPrint('Cannot add yourself as a friend');
        return false;
      }

      // Add friend to current user's friends list
      await _firestore
          .collection('friends')
          .doc(currentUserId)
          .collection('friendsList')
          .doc(friendId)
          .set({
        'friendId': friendId,
        'friendName': friendName,
        'addedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('Friend added: $friendName');
      return true;
    } catch (e) {
      debugPrint('Failed to add friend: $e');
      return false;
    }
  }

  /// Remove a friend
  Future<bool> removeFriend(String friendId) async {
    try {
      if (Firebase.apps.isEmpty || currentUserId == null) {
        return false;
      }

      await _firestore
          .collection('friends')
          .doc(currentUserId)
          .collection('friendsList')
          .doc(friendId)
          .delete();

      debugPrint('Friend removed: $friendId');
      return true;
    } catch (e) {
      debugPrint('Failed to remove friend: $e');
      return false;
    }
  }

  /// Get list of friend IDs
  Future<List<String>> getFriendIds() async {
    try {
      if (Firebase.apps.isEmpty || currentUserId == null) {
        return [];
      }

      final snapshot = await _firestore
          .collection('friends')
          .doc(currentUserId)
          .collection('friendsList')
          .get();

      return snapshot.docs.map((doc) => doc.id).toList();
    } catch (e) {
      debugPrint('Failed to get friend IDs: $e');
      return [];
    }
  }

  /// Get list of friends with details
  Future<List<Map<String, dynamic>>> getFriends() async {
    try {
      if (Firebase.apps.isEmpty || currentUserId == null) {
        return [];
      }

      final snapshot = await _firestore
          .collection('friends')
          .doc(currentUserId)
          .collection('friendsList')
          .orderBy('addedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'friendId': doc.id,
          'friendName': data['friendName'] ?? 'Unknown',
          'addedAt': (data['addedAt'] as Timestamp?)?.toDate(),
        };
      }).toList();
    } catch (e) {
      debugPrint('Failed to get friends: $e');
      return [];
    }
  }

  /// Check if a user is a friend
  Future<bool> isFriend(String userId) async {
    try {
      if (Firebase.apps.isEmpty || currentUserId == null) {
        return false;
      }

      final doc = await _firestore
          .collection('friends')
          .doc(currentUserId)
          .collection('friendsList')
          .doc(userId)
          .get();

      return doc.exists;
    } catch (e) {
      debugPrint('Failed to check friend status: $e');
      return false;
    }
  }

  /// Search for users by name (simplified - in production, use proper search)
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      if (Firebase.apps.isEmpty || query.isEmpty) {
        return [];
      }

      // Note: This is a simplified search. In production, use a proper search solution
      // like Algolia or Elasticsearch for better performance
      final snapshot = await _firestore
          .collection('players')
          .where('playerName', isGreaterThanOrEqualTo: query)
          .where('playerName', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(20)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'userId': doc.id,
          'playerName': data['playerName'] ?? 'Unknown',
          'highScore': data['highScore'] ?? 0,
        };
      }).toList();
    } catch (e) {
      debugPrint('Failed to search users: $e');
      return [];
    }
  }
}
