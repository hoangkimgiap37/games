import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'player_data.dart';

class CloudSaveService {
  static final CloudSaveService instance = CloudSaveService._();
  CloudSaveService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? _userId;
  bool _isSyncing = false;

  /// Initialize and sign in anonymously if not signed in
  Future<void> initialize() async {
    try {
      // Check if Firebase is initialized
      if (Firebase.apps.isEmpty) {
        debugPrint('Firebase not initialized, skipping Cloud Save');
        return;
      }

      // Sign in anonymously if not signed in
      if (_auth.currentUser == null) {
        await _auth.signInAnonymously();
      }
      _userId = _auth.currentUser?.uid;
      debugPrint('CloudSave initialized with userId: $_userId');
    } on FirebaseAuthException catch (e) {
      debugPrint('CloudSave Auth Error: ${e.code} - ${e.message}');
      if (e.code == 'internal-error') {
        debugPrint(
            'HINT: Make sure "Anonymous" sign-in provider is enabled in Firebase Console -> Authentication -> Sign-in method');
      }
    } catch (e) {
      debugPrint('CloudSave initialization failed: $e');
      // Don't rethrow, just log and continue offline
    }
  }

  /// Save PlayerData to Firestore
  Future<void> saveToCloud(PlayerData playerData) async {
    if (_userId == null) {
      debugPrint('☁️ [CloudSave] saveToCloud skipped: userId is null');
      return;
    }
    if (_isSyncing) {
      debugPrint('☁️ [CloudSave] saveToCloud skipped: already syncing');
      return;
    }

    try {
      _isSyncing = true;
      debugPrint(
          '☁️ [CloudSave] Saving to cloud: totalCoins=${playerData.totalCoins}');

      final data = {
        'highScore': playerData.highScore,
        'currentLevel': playerData.currentLevel,
        'completedLevels': playerData.completedLevels,
        'levelHighScores': playerData.levelHighScores,
        'playerName': playerData.playerName,
        'totalCoins': playerData.totalCoins,
        'coinsSpentInShop': playerData.coinsSpentInShop,
        'purchasedItems': playerData.purchasedItems,
        'selectedSkin': playerData.selectedSkin,
        'lastSyncedAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('players')
          .doc(_userId)
          .set(data, SetOptions(merge: true));

      debugPrint(
          '☁️ [CloudSave] Successfully saved to cloud. totalCoins=${playerData.totalCoins}');
    } catch (e) {
      debugPrint('☁️ [CloudSave] Failed to save to cloud: $e');
    } finally {
      _isSyncing = false;
    }
  }

  /// Load PlayerData from Firestore
  Future<PlayerData?> loadFromCloud() async {
    if (_userId == null) {
      debugPrint('☁️ [CloudSave] loadFromCloud skipped: userId is null');
      return null;
    }

    try {
      debugPrint('☁️ [CloudSave] Loading from cloud...');
      final doc = await _firestore.collection('players').doc(_userId).get();

      if (!doc.exists) {
        debugPrint('☁️ [CloudSave] No cloud save found');
        return null;
      }

      final data = doc.data()!;
      final playerData = PlayerData()
        ..highScore = data['highScore'] ?? 0
        ..currentLevel = data['currentLevel'] ?? 1
        ..completedLevels = List<int>.from(data['completedLevels'] ?? [])
        ..levelHighScores = Map<int, int>.from(data['levelHighScores'] ?? {})
        ..playerName = data['playerName'] ?? 'Player'
        ..totalCoins = data['totalCoins'] ?? 0
        ..coinsSpentInShop = data['coinsSpentInShop'] ?? 0
        ..purchasedItems = List<String>.from(data['purchasedItems'] ?? [])
        ..selectedSkin = data['selectedSkin'] ?? 'default';

      debugPrint(
          '☁️ [CloudSave] Loaded from cloud: totalCoins=${playerData.totalCoins}');
      return playerData;
    } catch (e) {
      debugPrint('☁️ [CloudSave] Failed to load from cloud: $e');
      return null;
    }
  }

  /// Merge local and cloud data (take the best of both)
  PlayerData mergePlayerData(PlayerData local, PlayerData cloud) {
    debugPrint(
        '☁️ [CloudSave] Merging data: local.totalCoins=${local.totalCoins}, cloud.totalCoins=${cloud.totalCoins}');

    final mergedCoins = local.totalCoins > cloud.totalCoins
        ? local.totalCoins
        : cloud.totalCoins;

    debugPrint('☁️ [CloudSave] Merged totalCoins=$mergedCoins');

    return PlayerData()
      ..highScore =
          local.highScore > cloud.highScore ? local.highScore : cloud.highScore
      ..currentLevel = local.currentLevel > cloud.currentLevel
          ? local.currentLevel
          : cloud.currentLevel
      ..completedLevels =
          _mergeLists(local.completedLevels, cloud.completedLevels)
      ..levelHighScores =
          _mergeMaps(local.levelHighScores, cloud.levelHighScores)
      ..playerName =
          local.playerName.isNotEmpty ? local.playerName : cloud.playerName
      ..totalCoins = mergedCoins
      ..coinsSpentInShop = local.coinsSpentInShop > cloud.coinsSpentInShop
          ? local.coinsSpentInShop
          : cloud.coinsSpentInShop
      ..purchasedItems = _mergeLists(local.purchasedItems, cloud.purchasedItems)
      ..selectedSkin = local.selectedSkin != 'default'
          ? local.selectedSkin
          : cloud.selectedSkin;
  }

  List<T> _mergeLists<T>(List<T> list1, List<T> list2) {
    final merged = <T>{...list1, ...list2};
    return merged.toList();
  }

  Map<int, int> _mergeMaps(Map<int, int> map1, Map<int, int> map2) {
    final merged = <int, int>{...map1};
    map2.forEach((key, value) {
      if (!merged.containsKey(key) || merged[key]! < value) {
        merged[key] = value;
      }
    });
    return merged;
  }

  /// Sync: Load from cloud, merge with local, save back
  Future<PlayerData> syncPlayerData(PlayerData localData) async {
    debugPrint(
        '☁️ [CloudSave] syncPlayerData called with local.totalCoins=${localData.totalCoins}');
    await initialize();

    final cloudData = await loadFromCloud();

    if (cloudData == null) {
      // No cloud save, upload local
      debugPrint('☁️ [CloudSave] No cloud data, uploading local data');
      await saveToCloud(localData);
      return localData;
    }

    // Merge and save
    debugPrint('☁️ [CloudSave] Merging local and cloud data...');
    final merged = mergePlayerData(localData, cloudData);
    await saveToCloud(merged);
    debugPrint(
        '☁️ [CloudSave] Sync complete. Final totalCoins=${merged.totalCoins}');
    return merged;
  }
}
