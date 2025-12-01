import 'package:jurassic_runner/game/dino_run/dino_run_game.dart';
import 'package:jurassic_runner/game/dino_run/style/assets.dart';
import 'package:jurassic_runner/game/dino_run/widget/menu_style.dart';
import 'package:flutter/material.dart';

import '../../common/audio_manager.dart';
import '../../../settings/settings.dart';
import '../../../settings/shared_settings_widget.dart';
import 'pause_menu.dart';

// This represents the settings menu overlay.
class SettingsMenu extends StatelessWidget {
  // An unique identified for this overlay.
  static const id = 'SettingsMenu';

  // Reference to parent game.
  final DinoRunGame game;

  const SettingsMenu(this.game, {super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController settings = game.settings;
    return Center(
      child: GlassCard(
        child: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Settings',
                style: DinoMenuStyle.titleStyle,
              ),
              const SizedBox(height: 40),
              SharedSettingsContent(
                settings: settings,
                showPlayerName: false,
                itemStyle: DinoMenuStyle.buttonTextStyle,
                activeColor: DinoMenuStyle.primaryColor,
                onMusicChanged: () {
                  // Handle music toggle - start or stop background music
                  if (settings.musicOn.value) {
                    AudioManager.instance
                        .startBgm(DinoAssets.audioPlatformerLoop);
                  } else {
                    AudioManager.instance.stopBgm();
                  }
                },
              ),
              const SizedBox(height: 20),
              GameButton(
                label: 'Back',
                icon: Icons.arrow_back_rounded,
                onPressed: () {
                  game.overlays.remove(SettingsMenu.id);
                  game.overlays.add(PauseMenu.id);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
