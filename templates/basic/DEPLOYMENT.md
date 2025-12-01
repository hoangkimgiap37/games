# 📋 Production Deployment Checklist

## Pre-Deployment

### Code Quality
- [ ] Run `flutter analyze` - no errors
- [ ] Run `flutter test` - all tests pass
- [ ] Code formatted with `dart format .`
- [ ] Remove debug prints and console logs
- [ ] Remove unused imports and files

### Firebase Configuration
- [ ] Replace mock `firebase_options.dart` with real config
- [ ] Enable Firebase Authentication (Anonymous)
- [ ] Set Firestore security rules
- [ ] Test cloud save on real device
- [ ] Monitor Firebase usage limits

### Assets & Branding
- [ ] Add app icon (1024x1024 for iOS, various sizes for Android)
- [ ] Add splash screen
- [ ] Update app name in `pubspec.yaml`
- [ ] Update bundle ID (iOS) and package name (Android)
- [ ] Add app screenshots (all required sizes)

### Legal & Privacy
- [ ] Create privacy policy
- [ ] Add terms of service (if needed)
- [ ] Add support email/website
- [ ] GDPR compliance check
- [ ] Age rating determination

---

## iOS Deployment

### Prerequisites
- [ ] Apple Developer Account ($99/year)
- [ ] Xcode installed
- [ ] Valid signing certificate

### Steps
1. **Update Info.plist**
```bash
open ios/Runner/Info.plist
```
- [ ] Update `CFBundleDisplayName` (app name)
- [ ] Update `CFBundleIdentifier` (bundle ID)
- [ ] Add required permissions (if any)

2. **Configure Signing**
```bash
open ios/Runner.xcworkspace
```
- [ ] Select Runner target
- [ ] Signing & Capabilities tab
- [ ] Select your team
- [ ] Choose provisioning profile

3. **Build Archive**
```bash
flutter build ios --release
```
- [ ] Open Xcode
- [ ] Product → Archive
- [ ] Wait for archive to complete

4. **Upload to App Store Connect**
- [ ] Window → Organizer
- [ ] Select archive
- [ ] Click "Distribute App"
- [ ] Follow wizard

5. **App Store Connect**
- [ ] Create app listing
- [ ] Add screenshots
- [ ] Write description
- [ ] Set pricing
- [ ] Submit for review

### iOS Checklist
- [ ] App icon (all sizes)
- [ ] Launch screen
- [ ] Screenshots (6.5", 5.5", iPad)
- [ ] Privacy policy URL
- [ ] Support URL
- [ ] App description (4000 chars max)
- [ ] Keywords
- [ ] Age rating
- [ ] Pricing

---

## Android Deployment

### Prerequisites
- [ ] Google Play Developer Account ($25 one-time)
- [ ] Keystore file for signing

### Steps
1. **Create Keystore**
```bash
keytool -genkey -v -keystore ~/dino-run-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias dino-run
```

2. **Configure Signing**
Create `android/key.properties`:
```properties
storePassword=<password>
keyPassword=<password>
keyAlias=dino-run
storeFile=/Users/nguyengiap/dino-run-key.jks
```

Update `android/app/build.gradle`:
```gradle
// Add before android block
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    ...
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

3. **Build APK/Bundle**
```bash
# App Bundle (recommended)
flutter build appbundle --release

# Or APK
flutter build apk --release
```

4. **Upload to Play Console**
- [ ] Go to play.google.com/console
- [ ] Create app
- [ ] Upload bundle/APK
- [ ] Fill out store listing
- [ ] Submit for review

### Android Checklist
- [ ] App icon (512x512 PNG)
- [ ] Feature graphic (1024x500)
- [ ] Screenshots (phone, tablet, 7-inch tablet)
- [ ] Privacy policy URL
- [ ] App description (4000 chars max)
- [ ] Short description (80 chars)
- [ ] Category
- [ ] Content rating
- [ ] Pricing

---

## Web Deployment

### Build
```bash
flutter build web --release
```

### Deploy Options

#### Option 1: Firebase Hosting
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Initialize
firebase init hosting

# Deploy
firebase deploy --only hosting
```

#### Option 2: GitHub Pages
```bash
# Build
flutter build web --release --base-href "/dino-run/"

# Copy to gh-pages branch
cp -r build/web/* ../dino-run-gh-pages/

# Push
cd ../dino-run-gh-pages
git add .
git commit -m "Deploy"
git push
```

#### Option 3: Netlify
1. Drag `build/web` folder to netlify.com
2. Or connect GitHub repo
3. Build command: `flutter build web --release`
4. Publish directory: `build/web`

### Web Checklist
- [ ] Favicon
- [ ] Meta tags (title, description)
- [ ] Open Graph tags (for social sharing)
- [ ] Analytics (Google Analytics, etc.)
- [ ] Custom domain (optional)

---

## Testing

### Pre-Release Testing
- [ ] Test on iOS device (not just simulator)
- [ ] Test on Android device (not just emulator)
- [ ] Test on different screen sizes
- [ ] Test offline mode
- [ ] Test cloud save sync
- [ ] Test all power-ups
- [ ] Test all achievements
- [ ] Test shop purchases
- [ ] Test level progression

### Beta Testing
- [ ] TestFlight (iOS) - invite testers
- [ ] Google Play Internal Testing (Android)
- [ ] Collect feedback
- [ ] Fix critical bugs
- [ ] Iterate

---

## Analytics & Monitoring

### Firebase Analytics (Recommended)
```bash
flutter pub add firebase_analytics
```

Track events:
- Level completed
- Coins collected
- Power-up used
- Shop purchase
- Achievement unlocked

### Crashlytics
```bash
flutter pub add firebase_crashlytics
```

Catch crashes:
```dart
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
```

### Performance Monitoring
```bash
flutter pub add firebase_performance
```

---

## Post-Launch

### Day 1
- [ ] Monitor crash reports
- [ ] Check analytics
- [ ] Respond to reviews
- [ ] Fix critical bugs

### Week 1
- [ ] Analyze user behavior
- [ ] Identify drop-off points
- [ ] Plan updates
- [ ] Engage with community

### Month 1
- [ ] Release update with fixes
- [ ] Add requested features
- [ ] Optimize performance
- [ ] Improve retention

---

## Marketing (Optional)

### Pre-Launch
- [ ] Create landing page
- [ ] Build social media presence
- [ ] Create trailer video
- [ ] Reach out to influencers

### Launch
- [ ] Post on Reddit (r/FlutterDev, r/gamedev)
- [ ] Post on Twitter/X
- [ ] Submit to app review sites
- [ ] Press release

### Post-Launch
- [ ] Regular updates
- [ ] Community engagement
- [ ] User feedback implementation
- [ ] Seasonal events

---

## Maintenance

### Regular Tasks
- [ ] Monitor Firebase usage
- [ ] Check crash reports
- [ ] Respond to reviews
- [ ] Update dependencies
- [ ] Security patches

### Quarterly
- [ ] Major feature update
- [ ] Performance optimization
- [ ] UI refresh
- [ ] New content (levels, achievements)

---

## Rollback Plan

### If Critical Bug Found
1. Pull app from store (if severe)
2. Fix bug immediately
3. Test thoroughly
4. Submit emergency update
5. Communicate with users

### Version Control
- [ ] Tag releases in Git
- [ ] Keep previous APK/IPA
- [ ] Document changes
- [ ] Maintain changelog

---

## Success Metrics

### KPIs to Track
- Downloads
- Daily Active Users (DAU)
- Retention (Day 1, Day 7, Day 30)
- Session length
- Coins collected
- Shop purchases
- Achievement completion rate
- Crash-free rate (target: >99%)

### Goals
- Week 1: 100 downloads
- Month 1: 1000 downloads
- Month 3: 5000 downloads
- Year 1: 50,000 downloads

---

## Resources

### Documentation
- [Flutter Deployment](https://docs.flutter.dev/deployment)
- [iOS App Store](https://developer.apple.com/app-store/)
- [Google Play Console](https://play.google.com/console)
- [Firebase Hosting](https://firebase.google.com/docs/hosting)

### Tools
- [App Icon Generator](https://appicon.co)
- [Screenshot Generator](https://www.applaunchpad.com)
- [ASO Tools](https://www.apptweak.com)

---

**Status**: 🚀 Ready to deploy after completing checklist!
