import 'package:flutter/material.dart';

import 'custom_name_dialog.dart';
import 'settings.dart';

/// A shared settings widget that can be used in both the home settings screen
/// and the in-game pause menu settings overlay.
class SharedSettingsContent extends StatelessWidget {
  final SettingsController settings;
  final bool showPlayerName;
  final TextStyle? titleStyle;
  final TextStyle? itemStyle;
  final Color? activeColor;
  final VoidCallback? onMusicChanged;
  final VoidCallback? onSoundChanged;

  const SharedSettingsContent({
    super.key,
    required this.settings,
    this.showPlayerName = false,
    this.titleStyle,
    this.itemStyle,
    this.activeColor,
    this.onMusicChanged,
    this.onSoundChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Player Name (optional)
        if (showPlayerName) ...[
          _buildPlayerNameRow(context),
          const SizedBox(height: 20),
        ],

        // Sound FX Toggle
        ValueListenableBuilder<bool>(
          valueListenable: settings.soundsOn,
          builder: (context, soundsOn, child) {
            return SwitchListTile(
              activeColor: activeColor,
              title: Text(
                'Sound FX',
                style: itemStyle,
              ),
              secondary: Icon(soundsOn ? Icons.graphic_eq : Icons.volume_off),
              value: soundsOn,
              onChanged: (bool value) {
                settings.toggleSoundsOn();
                onSoundChanged?.call();
              },
            );
          },
        ),

        // Music Toggle
        ValueListenableBuilder<bool>(
          valueListenable: settings.musicOn,
          builder: (context, musicOn, child) {
            return SwitchListTile(
              activeColor: activeColor,
              title: Text(
                'Music',
                style: itemStyle,
              ),
              secondary: Icon(musicOn ? Icons.music_note : Icons.music_off),
              value: musicOn,
              onChanged: (bool value) {
                settings.toggleMusicOn();
                onMusicChanged?.call();
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildPlayerNameRow(BuildContext context) {
    return InkResponse(
      highlightShape: BoxShape.rectangle,
      onTap: () => showCustomNameDialog(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Name',
              style: itemStyle,
            ),
            ValueListenableBuilder<String>(
              valueListenable: settings.playerName,
              builder: (context, name, child) => Text(
                "'$name'",
                style: itemStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
