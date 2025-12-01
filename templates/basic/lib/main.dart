// Copyright 2022, the Flutter project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:developer' as dev;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:logging/logging.dart';
import 'package:provider/provider.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'app_lifecycle/app_lifecycle.dart';
import 'game/common/player_data.dart';
import 'game/common/achievement_manager.dart';
import 'game/common/ad_manager.dart';
import 'player_progress/player_progress.dart';
import 'router.dart';
import 'settings/settings.dart';
import 'style/palette.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  // Basic logging setup.
  Logger.root.level = kDebugMode ? Level.FINE : Level.INFO;
  Logger.root.onRecord.listen((record) {
    dev.log(
      record.message,
      time: record.time,
      level: record.level.value,
      name: record.loggerName,
    );
  });

  WidgetsFlutterBinding.ensureInitialized();

  // Put game into full screen mode on mobile devices.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  // Lock the game to landscape mode for better gameplay.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  await initHive();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Ignore error if Firebase is not configured properly yet
    // This allows the app to run even with the mock config
    debugPrint("Firebase initialization failed: $e");
  }

  // Initialize AdMob
  try {
    final adManager = AdManager.instance; // Use static import
    await adManager.initialize();
  } catch (e) {
    debugPrint("AdMob initialization failed: $e");
  }

  runApp(const MyApp());
}

// This function will initilize hive with apps documents directory.
// Additionally it will also register all the hive adapters.
Future<void> initHive() async {
  // For web hive does not need to be initialized.
  if (!kIsWeb) {
    final dir = await getApplicationDocumentsDirectory();
    Hive.init(dir.path);
  }

  Hive.registerAdapter<PlayerData>(PlayerDataAdapter());

  // Open the PlayerData box with error handling
  // Use the same box name as in DinoRunGame for consistency
  try {
    await Hive.openBox<PlayerData>('DinoRun.PlayerDataBox');
  } catch (e) {
    // If there's an error opening the box (e.g., schema mismatch),
    // delete it and create a new one
    debugPrint('Error opening PlayerData box: $e');
    debugPrint('Deleting corrupted box and creating fresh one...');

    if (!kIsWeb) {
      final dir = await getApplicationDocumentsDirectory();
      final boxFile = File('${dir.path}/DinoRun.PlayerDataBox.hive');
      final lockFile = File('${dir.path}/DinoRun.PlayerDataBox.lock');

      if (await boxFile.exists()) await boxFile.delete();
      if (await lockFile.exists()) await lockFile.delete();
    }

    // Try opening again
    await Hive.openBox<PlayerData>('DinoRun.PlayerDataBox');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLifecycleObserver(
      child: MultiProvider(
        // This is where you add objects that you want to have available
        // throughout your game.
        //
        // Every widget in the game can access these objects by calling
        // `context.watch()` or `context.read()`.
        providers: [
          Provider(create: (context) => SettingsController()),
          Provider(create: (context) => Palette()),
          ChangeNotifierProvider(create: (context) => PlayerProgress()),
          ChangeNotifierProvider(
            create: (context) {
              debugPrint('🚀 [Main] Creating PlayerData provider...');
              // Load PlayerData from Hive or create new instance
              // Use the same box name as DinoRunGame
              final box = Hive.box<PlayerData>('DinoRun.PlayerDataBox');

              // Get the PlayerData with key 'DinoRun.PlayerData'
              final playerData = box.get('DinoRun.PlayerData');

              if (playerData == null) {
                debugPrint('🚀 [Main] No PlayerData found, creating new one');
                final newPlayerData = PlayerData();
                box.put('DinoRun.PlayerData', newPlayerData);
                // Initial sync
                newPlayerData.syncWithCloud();
                debugPrint(
                    '🚀 [Main] Created PlayerData with totalCoins=${newPlayerData.totalCoins}');
                return newPlayerData;
              }

              debugPrint(
                  '🚀 [Main] Loaded existing PlayerData with totalCoins=${playerData.totalCoins}');
              // Sync on startup
              playerData.syncWithCloud();
              return playerData;
            },
          ),
          ChangeNotifierProxyProvider<PlayerData, AchievementManager>(
            create: (context) => AchievementManager(context.read<PlayerData>()),
            update: (context, playerData, previous) =>
                previous ?? AchievementManager(playerData),
          ),
        ],
        child: Builder(builder: (context) {
          final palette = context.watch<Palette>();

          return MaterialApp.router(
            title: 'Dino Run - Endless Runner',
            theme: ThemeData.from(
              colorScheme: ColorScheme.fromSeed(
                seedColor: palette.darkPen,
                surface: palette.backgroundMain,
              ),
              textTheme: TextTheme(
                bodyMedium: TextStyle(color: palette.ink),
              ),
              useMaterial3: true,
            ).copyWith(
              // Make buttons more fun.
              filledButtonTheme: FilledButtonThemeData(
                style: FilledButton.styleFrom(
                  textStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            routeInformationProvider: router.routeInformationProvider,
            routeInformationParser: router.routeInformationParser,
            routerDelegate: router.routerDelegate,
          );
        }),
      ),
    );
  }
}
