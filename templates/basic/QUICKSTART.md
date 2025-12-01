# 🚀 Quick Start Guide - Dino Run

## 1. First Time Setup (5 minutes)

### Install Dependencies
```bash
cd /Users/nguyengiap/iprojects/games/templates/basic
flutter pub get
```

### Run the Game
```bash
# iOS Simulator
flutter run

# Or specific device
flutter run -d "iPhone 16 Plus"
flutter run -d chrome  # Web
flutter run -d macos   # macOS
```

**Note**: Game works immediately with mock Firebase config. Cloud save will be disabled until you configure real Firebase.

---

## 2. Configure Firebase (Optional - 10 minutes)

### Prerequisites
- Google account
- Firebase project (create at [console.firebase.google.com](https://console.firebase.google.com))

### Steps

1. **Install FlutterFire CLI**
```bash
dart pub global activate flutterfire_cli
```

2. **Login to Firebase**
```bash
firebase login
```

3. **Configure Project**
```bash
flutterfire configure
```

Follow prompts:
- Select or create Firebase project
- Choose platforms (iOS, Android, Web)
- Confirm bundle IDs

4. **Verify**
Check that `lib/firebase_options.dart` was updated with real config.

5. **Run Again**
```bash
flutter run
```

Cloud save should now work! Check console for "CloudSave initialized with userId: ..."

---

## 3. Game Controls

### Gameplay
- **Tap/Click**: Jump
- **Mid-Air Tap** (with Double Jump power-up): Second jump

### Menus
- **Level Select**: Choose from 10 levels
- **Shop**: Purchase skins and power-up packs
- **Achievements**: View progress and claim rewards

---

## 4. Testing Features

### Test Coin System
1. Start any level
2. Collect coins (yellow circles)
3. Check coin count in HUD (top-left)
4. Return to Level Select → see total coins updated

### Test Power-Ups
1. Collect power-up (colored circle with letter)
2. Observe effect:
   - **S** (Shield): Glow effect, protects from one hit
   - **M** (Magnet): Coins auto-attract
   - **D** (Double Jump): Jump in mid-air
   - **B** (Speed Boost): Game speeds up

### Test Shop
1. Level Select → **SHOP** button
2. Purchase a skin or power-up pack
3. Coins deducted
4. Item marked as "PURCHASED" or "SELECTED"

### Test Achievements
1. Level Select → **AWARDS** button
2. Play game to make progress
3. Return to Achievements screen
4. See progress bars update
5. Claim rewards when completed

### Test Cloud Save (if Firebase configured)
1. Play game, collect coins
2. Check console: "PlayerData saved to cloud"
3. Close app
4. Reopen app
5. Check console: "PlayerData loaded from cloud"
6. Coins should persist

---

## 5. Customization Quick Tips

### Change Level Difficulty
Edit `lib/game/dino_run/model/level_data.dart`:
```dart
LevelData(
  id: 1,
  requiredScore: 500,  // Lower = easier
  enemySpawnRate: 2.0, // Higher = more enemies
  enemySpeedMultiplier: 1.0, // Higher = faster enemies
)
```

### Add More Coins
Edit `lib/game/common/player_data.dart`:
```dart
// Give player 1000 coins on start
int totalCoins = 1000;
```

### Unlock All Levels
Already done! Check `lib/game/common/player_data.dart`:
```dart
bool isLevelUnlocked(int levelId) => true; // All unlocked
```

---

## 6. Troubleshooting

### "Firebase initialization failed"
**Expected** with mock config. Either:
- Ignore (game works offline)
- Configure real Firebase (see section 2)

### "No devices found"
Start iOS Simulator:
```bash
open -a Simulator
# Wait for simulator to boot, then
flutter run
```

### "Hive error: type 'Null' is not a subtype"
Delete Hive data:
```bash
# iOS Simulator
rm -rf ~/Library/Developer/CoreSimulator/Devices/*/data/Containers/Data/Application/*/Documents/*.hive

# Then run again
flutter run
```

### UI Overflow Errors
Normal during development. Check console for specific widget causing issue.

---

## 7. Build for Production

### iOS
```bash
flutter build ios --release
# Open Xcode to archive and upload
open ios/Runner.xcworkspace
```

### Android
```bash
flutter build apk --release
# APK at: build/app/outputs/flutter-apk/app-release.apk
```

### Web
```bash
flutter build web --release
# Deploy build/web/ to hosting
```

---

## 8. Next Steps

### Immediate
- [ ] Play through all 10 levels
- [ ] Test all power-ups
- [ ] Purchase items in shop
- [ ] Complete achievements

### Development
- [ ] Configure real Firebase project
- [ ] Add more achievements
- [ ] Customize levels
- [ ] Add your own assets

### Production
- [ ] Test on real devices
- [ ] Add app icons
- [ ] Create screenshots
- [ ] Submit to App Store / Play Store

---

## 9. Useful Commands

```bash
# Hot reload (while running)
# Press 'r' in terminal

# Hot restart
# Press 'R' in terminal

# Clean build
flutter clean
flutter pub get

# Check for issues
flutter doctor

# Analyze code
flutter analyze

# Format code
dart format .

# Run tests
flutter test
```

---

## 10. Resources

- **Flutter Docs**: https://docs.flutter.dev
- **Flame Docs**: https://docs.flame-engine.org
- **Firebase Docs**: https://firebase.google.com/docs/flutter
- **This Project**: See `README.md` and `IMPLEMENTATION.md`

---

## 🎮 Have Fun!

You're all set! Start playing and customizing your Dino Run game.

**Questions?** Check `IMPLEMENTATION.md` for detailed technical info.
