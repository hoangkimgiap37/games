// Copyright 2022, the Flutter project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../game/dino_run/widget/menu_style.dart';
import 'settings.dart';
import 'shared_settings_widget.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              DinoMenuStyle.primaryColor,
              DinoMenuStyle.primaryColor.withOpacity(0.7),
              DinoMenuStyle.secondaryColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 28),
                      onPressed: () => context.pop(),
                    ),
                    const Text(
                      'SETTINGS',
                      style: TextStyle(
                        fontFamily: 'Audiowide',
                        fontSize: 24,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            blurRadius: 10.0,
                            color: Colors.black,
                            offset: Offset(2.0, 2.0),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Settings Content
              Expanded(
                child: Center(
                  child: GlassCard(
                    opacity: 0.5,
                    child: SizedBox(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: SharedSettingsContent(
                          settings: settings,
                          showPlayerName: true,
                          itemStyle: DinoMenuStyle.buttonTextStyle
                              .copyWith(fontSize: 20),
                          activeColor: DinoMenuStyle.accentColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
