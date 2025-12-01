# 🦖 Dino Run - Enhanced Endless Runner Game

A feature-rich endless runner game built with Flutter & Flame, featuring coins, power-ups, achievements, cloud save, and stunning visual effects.

## 🎮 Features

### Core Gameplay
- **Multi-Level System**: 10 unique levels with different themes and difficulty
- **Endless Runner Mechanics**: Jump, dodge enemies, collect coins
- **Progressive Difficulty**: Enemy spawn rates and speeds increase per level
- **Lives System**: 5 lives per run with visual feedback

### 💰 Economy System
- **Coin Collection**: Collect coins during gameplay (ground & air spawns)
- **Persistent Currency**: Total coins saved across sessions
- **Shop System**: Purchase skins and power-up packs
- **Visual Feedback**: Sparkle particles on collection

### ⚡ Power-Ups
- **Shield**: Protects from one enemy hit (with explosion effect)
- **Speed Boost**: Increases game speed temporarily
- **Magnet**: Auto-attracts nearby coins
- **Double Jump**: Allows mid-air jump

### 🏆 Achievements & Progression
- **Achievement Tracking**: 
  - First Jump
  - Coin Collector (collect 100 coins)
  - High Scorer (reach score 1000)
  - Power User (use 10 power-ups)
- **Cloud Save**: Auto-sync progress to Firebase Firestore
- **Achievements UI**: View progress and claim coin rewards

### 🎨 Visual & Audio Polish
- **Particle Effects**:
  - Dust particles on landing
  - Explosion on shield break
  - Sparkles on coin collection
  - Power-up pickup effects
- **Combo System**: Visual feedback for coin collection streaks (x5, x10, x20+)
- **Dynamic Backgrounds**: 5 themed backgrounds (Desert, Forest, Mountain, Night, Sunset)
- **Sound Effects**: Jump, hurt, coin collection sounds

### ☁️ Firebase Integration
- **Anonymous Authentication**: Automatic sign-in
- **Cloud Firestore**: Auto-sync player data
- **Offline Support**: Graceful degradation when offline
- **Data Merging**: Smart merge when syncing from multiple devices

## 🏗️ Architecture

### Modular Design
```
lib/
├── game/
│   ├── common/              # Shared game logic
│   │   ├── achievement.dart
│   │   ├── achievement_manager.dart
│   │   ├── audio_manager.dart
│   │   ├── cloud_save_service.dart
│   │   ├── game_theme.dart
│   │   ├── player_data.dart
│   │   ├── power_up_type.dart
│   │   └── shop_item.dart
│   └── dino_run/           # Dino Run specific
│       ├── components/      # Game entities
│       │   ├── background.dart
│       │   ├── coin.dart
│       │   ├── coin_manager.dart
│       │   ├── combo_manager.dart
│       │   ├── dino.dart
│       │   ├── enemy.dart
│       │   ├── enemy_manager.dart
│       │   ├── power_up.dart
│       │   └── power_up_manager.dart
│       ├── effects/         # Visual effects
│       │   └── particle_effects.dart
│       ├── model/           # Data models
│       │   └── level_data.dart
│       └── widget/          # UI screens
│           ├── achievements_screen.dart
│           ├── hud.dart
│           ├── level_select_screen.dart
│           ├── shop_screen.dart
│           └── ...
```

### Key Systems

#### 1. **PlayerData** (Hive + Cloud Sync)
- Persistent local storage with Hive
- Auto-sync to Firestore on changes
- Tracks: coins, scores, levels, purchases, achievements

#### 2. **Achievement System**
- `AchievementManager` tracks progress
- `Achievement` class with types: collectCoins, reachScore, playGames, usePowerUps
- Integrated into game events (jump, coin collection, etc.)

#### 3. **Particle Effects**
- `ParticleEffects` helper class
- Reusable effects: dust, explosion, sparkle, power-up pickup
- Integrated into game actions

#### 4. **Combo System**
- `ComboManager` tracks coin streaks
- Visual text feedback with color grading
- Auto-reset after 2 seconds

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0+)
- Dart SDK (3.0+)
- Firebase project (optional, mock config provided)

### Installation

1. **Clone the repository**
```bash
git clone <your-repo-url>
cd dino-run
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Configure Firebase** (Optional)
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase
flutterfire configure
```

4. **Run the app**
```bash
flutter run
```

## 🔧 Configuration

### Firebase Setup (Optional)
If you want cloud save functionality:

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Run `flutterfire configure`
3. Select your project and platforms (iOS, Android, Web)
4. The tool will generate `lib/firebase_options.dart`

**Note**: The app works offline with a mock Firebase config. Cloud save will be disabled until you configure a real Firebase project.

### Customization

#### Add New Levels
Edit `lib/game/dino_run/model/level_data.dart`:
```dart
static final allLevels = [
  LevelData(
    id: 11,
    name: 'Your Level',
    description: 'Description',
    requiredScore: 1500,
    backgroundTheme: BackgroundTheme.custom,
    enemySpawnRate: 1.5,
    enemySpeedMultiplier: 1.3,
  ),
];
```

#### Add New Achievements
Edit `lib/game/common/achievement_manager.dart`:
```dart
Achievement(
  id: 'new_achievement',
  title: 'Achievement Name',
  description: 'Description',
  coinReward: 100,
  type: AchievementType.collectCoins,
  targetValue: 500,
),
```

#### Add New Shop Items
Edit `lib/game/common/shop_item.dart`:
```dart
ShopItem(
  id: 'new_skin',
  name: 'Skin Name',
  description: 'Description',
  price: 500,
  type: ShopItemType.skin,
  iconAsset: 'assets/images/skin.png',
),
```

## 📱 Supported Platforms
- ✅ iOS (15.0+)
- ✅ Android
- ✅ Web
- ✅ macOS
- ✅ Windows

## 🎯 Roadmap

### Completed ✅
- [x] Multi-level system
- [x] Coin economy
- [x] Power-ups system
- [x] Shop UI
- [x] Achievement tracking
- [x] Firebase cloud save
- [x] Particle effects
- [x] Combo system

### Future Enhancements 🚧
- [ ] Daily missions system
- [ ] Global leaderboard
- [ ] Character variations (5 dinos with unique abilities)
- [ ] More achievements (20+ total)
- [ ] Social features (share scores)
- [ ] In-app purchases

## 🛠️ Tech Stack
- **Framework**: Flutter 3.x
- **Game Engine**: Flame 1.30+
- **State Management**: Provider
- **Local Storage**: Hive
- **Backend**: Firebase (Auth, Firestore)
- **Audio**: flame_audio

## 📄 License
This project is licensed under the BSD-style license - see the LICENSE file for details.

## 🙏 Acknowledgments
- Flame engine community
- Flutter team
- Original Dino Run game inspiration

## 📞 Support
For issues or questions, please open an issue on GitHub.

---

**Made with ❤️ using Flutter & Flame**
