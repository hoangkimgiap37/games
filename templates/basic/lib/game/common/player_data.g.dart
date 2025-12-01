// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_data.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PlayerDataAdapter extends TypeAdapter<PlayerData> {
  @override
  final int typeId = 0;

  @override
  PlayerData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PlayerData()
      ..highScore = fields[1] as int
      ..currentLevel = fields[2] as int
      ..completedLevels = (fields[3] as List).cast<int>()
      ..levelHighScores = (fields[4] as Map).cast<int, int>()
      ..playerName = fields[5] as String
      ..totalCoins = (fields[6] as int?) ?? 0
      ..coinsSpentInShop = (fields[7] as int?) ?? 0
      ..purchasedItems = (fields[8] as List?)?.cast<String>() ?? []
      ..selectedSkin = (fields[9] as String?) ?? 'default';
  }

  @override
  void write(BinaryWriter writer, PlayerData obj) {
    writer
      ..writeByte(9)
      ..writeByte(1)
      ..write(obj.highScore)
      ..writeByte(2)
      ..write(obj.currentLevel)
      ..writeByte(3)
      ..write(obj.completedLevels)
      ..writeByte(4)
      ..write(obj.levelHighScores)
      ..writeByte(5)
      ..write(obj.playerName)
      ..writeByte(6)
      ..write(obj.totalCoins)
      ..writeByte(7)
      ..write(obj.coinsSpentInShop)
      ..writeByte(8)
      ..write(obj.purchasedItems)
      ..writeByte(9)
      ..write(obj.selectedSkin);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayerDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
