# Firebase Configuration Guide

## Current Status
✅ **Firebase dependencies installed**
✅ **Mock configuration in place** (`lib/firebase_options.dart`)
✅ **Cloud save code implemented**
⚠️ **Real Firebase project needed for cloud save to work**

## What Works Now (Without Real Firebase)
- ✅ Game runs perfectly
- ✅ All features work (coins, power-ups, shop, achievements)
- ✅ Local save with Hive
- ❌ Cloud save disabled (gracefully)

## What You Need to Enable Cloud Save

### Option 1: Use Existing Firebase Project
If you already have a Firebase project:

1. **Run FlutterFire Configure**
```bash
cd /Users/nguyengiap/iprojects/games/templates/basic
flutterfire configure
```

2. **Select Your Project**
- Choose existing project from list
- Select platforms (iOS, Android, Web)
- Confirm bundle IDs

3. **Done!**
The tool will update `lib/firebase_options.dart` with real credentials.

### Option 2: Create New Firebase Project

1. **Go to Firebase Console**
https://console.firebase.google.com

2. **Create Project**
- Click "Add project"
- Name: "Dino Run" (or your choice)
- Enable Google Analytics (optional)
- Wait for project creation

3. **Run FlutterFire Configure**
```bash
flutterfire configure
```

4. **Select New Project**
- Choose the project you just created
- Select platforms
- Confirm

### Option 3: Keep Mock Config (Offline Only)
If you don't need cloud save:
- Do nothing!
- Game works perfectly offline
- All progress saved locally with Hive

## Firebase Project Configuration

### Current Configuration
```
Project ID: dino-run-5c333
Account: stevejap1467@gmail.com
Platforms: iOS, Android, Web, macOS, Windows
```

### Bundle IDs Used
- iOS: `com.example.basic`
- Android: `com.example.basic`
- Web: `dino_run (web)`
- macOS: `com.example.basic`
- Windows: `dino_run (windows)`

### Firebase Services Used
1. **Firebase Core**: Initialization
2. **Firebase Auth**: Anonymous authentication
3. **Cloud Firestore**: Player data storage

## Data Stored in Firestore

### Collection: `players`
Document ID: `{userId}` (from Firebase Auth)

### Document Structure
```json
{
  "highScore": 1500,
  "currentLevel": 5,
  "completedLevels": [1, 2, 3, 4],
  "levelHighScores": {
    "1": 800,
    "2": 950,
    "3": 1200,
    "4": 1500
  },
  "playerName": "Player",
  "totalCoins": 2500,
  "coinsSpentInShop": 500,
  "purchasedItems": ["skin_red", "powerup_shield_pack"],
  "selectedSkin": "skin_red",
  "lastSyncedAt": "2024-11-28T12:00:00Z"
}
```

## Security Rules (Recommended)

### Firestore Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Players can only read/write their own data
    match /players/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

To apply:
1. Go to Firebase Console → Firestore Database → Rules
2. Paste the rules above
3. Click "Publish"

## Testing Cloud Save

### 1. Verify Firebase Initialization
Check console logs when app starts:
```
✅ CloudSave initialized with userId: abc123...
❌ Firebase not initialized, skipping Cloud Save
```

### 2. Test Save
1. Play game, collect coins
2. Check console:
```
PlayerData saved to cloud
```

### 3. Test Load
1. Close app completely
2. Reopen app
3. Check console:
```
PlayerData loaded from cloud
```

### 4. Test Merge (Multi-Device)
1. Play on Device A, collect 100 coins
2. Play on Device B, collect 50 coins
3. Open Device A again
4. Should have 150 coins (merged)

## Troubleshooting

### "Firebase initialization failed: internal-error"
**Cause**: Mock Firebase config or network issue
**Fix**: 
- Run `flutterfire configure` with real project
- Or ignore (game works offline)

### "CloudSave initialization failed: [firebase_auth/internal-error]"
**Cause**: Firebase Auth not properly configured
**Fix**:
1. Firebase Console → Authentication
2. Enable "Anonymous" sign-in method
3. Save

### "Permission denied" when saving
**Cause**: Firestore security rules too strict
**Fix**: Update rules (see Security Rules section above)

### Data not syncing between devices
**Possible causes**:
1. Different Firebase accounts
2. Offline mode
3. Firestore rules blocking access

**Debug**:
- Check userId in console logs (should be same)
- Check network connection
- Check Firestore rules

## Cost Considerations

### Firebase Free Tier (Spark Plan)
- ✅ **Firestore**: 1 GB storage, 50K reads/day, 20K writes/day
- ✅ **Auth**: Unlimited anonymous users
- ✅ **Hosting**: 10 GB storage, 360 MB/day transfer

### Estimated Usage (1000 active users)
- **Firestore Writes**: ~3000/day (3 saves per user)
- **Firestore Reads**: ~1000/day (1 load per user)
- **Storage**: ~1 MB (1 KB per user)

**Verdict**: Free tier is more than enough for this game!

## Privacy & Compliance

### Data Collected
- Anonymous user ID (Firebase Auth)
- Game progress (scores, levels, coins)
- Purchased items
- Achievement progress

### GDPR Compliance
- ✅ Anonymous data (no personal info)
- ✅ User can delete data (delete Firestore document)
- ✅ Data encrypted in transit (HTTPS)

### Privacy Policy (Required for App Store)
You need to add:
1. What data is collected
2. How it's used
3. How to delete data
4. Contact information

## Next Steps

### For Development
1. ✅ Keep mock config
2. ✅ Test all features offline
3. ✅ Implement remaining features

### For Production
1. ⚠️ Run `flutterfire configure` with real project
2. ⚠️ Enable Firebase Auth (Anonymous)
3. ⚠️ Set Firestore security rules
4. ⚠️ Test cloud save on real devices
5. ⚠️ Add privacy policy
6. ⚠️ Monitor Firebase usage

## Support

### Firebase Console
https://console.firebase.google.com/project/dino-run-5c333

### FlutterFire Documentation
https://firebase.flutter.dev

### Firebase Support
https://firebase.google.com/support

---

**Current Status**: ✅ Ready for offline use, ⚠️ Cloud save needs real Firebase config
