import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'cloud_save_service.dart';

part 'player_data.g.dart';

// This class stores the player progress presistently.
@HiveType(typeId: 0)
class PlayerData extends ChangeNotifier with HiveObjectMixin {
  @HiveField(1)
  int highScore = 0;

  int _lives = 5;

  int get lives => _lives;
  set lives(int value) {
    if (value <= 5 && value >= 0) {
      _lives = value;
      notifyListeners();
    }
  }

  int _currentScore = 0;

  int get currentScore => _currentScore;
  set currentScore(int value) {
    _currentScore = value;

    if (highScore < _currentScore) {
      highScore = _currentScore;
    }

    notifyListeners();
    save();
  }

  int _coinCount = 0;
  int get coinCount => _coinCount;
  set coinCount(int value) {
    _coinCount = value;
    notifyListeners();
  }

  @HiveField(2)
  int currentLevel = 1;

  @HiveField(3)
  List<int> completedLevels = [];

  @HiveField(4)
  Map<int, int> levelHighScores = {};

  @HiveField(5)
  String playerName = 'Player';

  @HiveField(6)
  int totalCoins = 0;

  @HiveField(7)
  int coinsSpentInShop = 0;

  @HiveField(8)
  List<String> purchasedItems = [];

  @HiveField(9)
  String selectedSkin = 'tard';

  bool isLevelUnlocked(int levelId) {
    // All levels unlocked for testing/development
    return true;
    // Original logic (commented out):
    // if (levelId == 1) return true; // Level 1 always unlocked
    // return completedLevels.contains(levelId - 1);
  }

  void completeLevel(int levelId, int score) {
    if (!completedLevels.contains(levelId)) {
      completedLevels.add(levelId);
    }

    // Update level high score
    if (!levelHighScores.containsKey(levelId) ||
        score > levelHighScores[levelId]!) {
      levelHighScores[levelId] = score;
    }

    notifyListeners();
    save();
  }

  // Coin management methods
  void addCoins(int amount) {
    debugPrint(
        '🪙 [PlayerData] addCoins called: amount=$amount, before=$totalCoins');
    totalCoins += amount;
    debugPrint('🪙 [PlayerData] After adding: totalCoins=$totalCoins');
    notifyListeners();
    save();
    debugPrint('🪙 [PlayerData] Save completed. Final totalCoins=$totalCoins');
  }

  bool canPurchase(int price) => totalCoins >= price;

  void purchase(String itemId, int price) {
    debugPrint(
        '🛒 [PlayerData] Purchase attempt: item=$itemId, price=$price, totalCoins=$totalCoins');
    if (canPurchase(price)) {
      totalCoins -= price;
      coinsSpentInShop += price;
      if (!purchasedItems.contains(itemId)) {
        purchasedItems.add(itemId);
      }
      debugPrint(
          '🛒 [PlayerData] Purchase successful. New totalCoins=$totalCoins');
      notifyListeners();
      save();
    } else {
      debugPrint('🛒 [PlayerData] Purchase FAILED: Not enough coins');
    }
  }

  void selectSkin(String skinId) {
    selectedSkin = skinId;
    notifyListeners();
    save();
  }

  // Cloud Save Integration
  Future<void> syncWithCloud() async {
    try {
      debugPrint(
          '☁️ [PlayerData] Starting cloud sync. Current totalCoins=$totalCoins');
      final cloudService = CloudSaveService.instance;
      await cloudService.initialize();

      // Sync and merge
      final mergedData = await cloudService.syncPlayerData(this);
      debugPrint(
          '☁️ [PlayerData] Cloud sync completed. Merged totalCoins=${mergedData.totalCoins}');

      // Update local data with merged result
      highScore = mergedData.highScore;
      currentLevel = mergedData.currentLevel;
      completedLevels = mergedData.completedLevels;
      levelHighScores = mergedData.levelHighScores;
      playerName = mergedData.playerName;
      totalCoins = mergedData.totalCoins;
      coinsSpentInShop = mergedData.coinsSpentInShop;
      purchasedItems = mergedData.purchasedItems;
      selectedSkin = mergedData.selectedSkin;

      debugPrint(
          '☁️ [PlayerData] Applied merged data. New totalCoins=$totalCoins');
      notifyListeners();
      save(); // Save merged data to Hive
    } catch (e) {
      debugPrint('☁️ [PlayerData] Sync failed: $e');
    }
  }

  @override
  void notifyListeners() {
    debugPrint(
        '🔔 [PlayerData] notifyListeners called. totalCoins=$totalCoins');
    super.notifyListeners();
    // Auto-save to cloud on changes (debounce could be added for optimization)
    debugPrint('☁️ [PlayerData] Triggering cloud save...');
    CloudSaveService.instance.saveToCloud(this);
  }
}
