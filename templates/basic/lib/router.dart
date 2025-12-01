// Copyright 2023, the Flutter project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:jurassic_runner/play_session/play_dino_run_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'settings/settings_screen.dart';
import 'style/my_transition.dart';
import 'style/palette.dart';
import 'game/dino_run/widget/level_select_screen.dart';
import 'game/dino_run/widget/shop_screen.dart';
import 'game/dino_run/widget/achievements_screen.dart';
import 'game/dino_run/widget/leaderboard_screen.dart';
import 'game/common/shop_item.dart';

/// The router describes the game's navigational hierarchy.
/// Simplified for single-game app (Dino Run only).
final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => buildMyTransition<void>(
        key: const ValueKey('home'),
        color: context.watch<Palette>().backgroundPlaySession,
        child:
            const PlayDinoRunScreen(levelId: 1), // Default level for Home Hub
      ),
      routes: [
        GoRoute(
          path: 'levels',
          pageBuilder: (context, state) => buildMyTransition<void>(
            key: const ValueKey('level_select'),
            color: context.watch<Palette>().backgroundPlaySession,
            child: const LevelSelectScreen(),
          ),
        ),
        GoRoute(
          path: 'settings',
          builder: (context, state) =>
              const SettingsScreen(key: Key('settings')),
        ),
        GoRoute(
          path: 'skins',
          builder: (context, state) => const ShopScreen(
              key: Key('skins'), initialTab: ShopItemType.skin),
        ),
        GoRoute(
          path: 'powerups',
          builder: (context, state) => const ShopScreen(
              key: Key('powerups'), initialTab: ShopItemType.powerUp),
        ),
        GoRoute(
          path: 'achievements',
          builder: (context, state) =>
              const AchievementsScreen(key: Key('achievements')),
        ),
        GoRoute(
          path: 'leaderboard',
          builder: (context, state) =>
              const LeaderboardScreen(key: Key('leaderboard')),
        ),
      ],
    ),
    GoRoute(
      path: '/play/:levelId',
      pageBuilder: (context, state) {
        final levelId =
            int.tryParse(state.pathParameters['levelId'] ?? '1') ?? 1;
        return buildMyTransition<void>(
          key: ValueKey('play_level_$levelId'),
          color: context.watch<Palette>().backgroundPlaySession,
          child: PlayDinoRunScreen(
            key: Key('play_level_$levelId'),
            levelId: levelId,
            showMainMenu: false, // Start game immediately, don't show menu
          ),
        );
      },
    ),
  ],
);
