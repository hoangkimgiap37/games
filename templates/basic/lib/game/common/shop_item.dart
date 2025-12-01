import 'player_data.dart';

enum ShopItemType {
  skin,
  powerUp,
  revive,
}

class ShopItem {
  final String id;
  final String name;
  final String description;
  final int price;
  final ShopItemType type;
  final String iconAsset;

  // For skins, this would be the sprite sheet path
  // For power-ups, this would be the type
  final String value;

  const ShopItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.type,
    required this.iconAsset,
    required this.value,
  });

  bool isPurchased(PlayerData playerData) {
    if (type == ShopItemType.skin) {
      return playerData.purchasedItems.contains(id) || id == 'tard';
    }
    return false; // Consumables are never "permanently" purchased in this sense
  }

  bool isSelected(PlayerData playerData) {
    if (type == ShopItemType.skin) {
      return playerData.selectedSkin == id;
    }
    return false;
  }
}

class ShopInventory {
  static const List<ShopItem> skins = [
    ShopItem(
      id: 'tard',
      name: 'Tard',
      description: 'The classic green dino',
      price: 0,
      type: ShopItemType.skin,
      iconAsset: 'assets/images/dino/gifs/DinoSprites_tard.gif',
      value: 'tard',
    ),
    ShopItem(
      id: 'doux',
      name: 'Doux',
      description: 'Yellow speedster',
      price: 500,
      type: ShopItemType.skin,
      iconAsset: 'assets/images/dino/gifs/DinoSprites_doux.gif',
      value: 'doux',
    ),
    ShopItem(
      id: 'mort',
      name: 'Mort',
      description: 'Red menace',
      price: 1000,
      type: ShopItemType.skin,
      iconAsset: 'assets/images/dino/gifs/DinoSprites_mort.gif',
      value: 'mort',
    ),
    ShopItem(
      id: 'vita',
      name: 'Vita',
      description: 'Blue guardian',
      price: 1500,
      type: ShopItemType.skin,
      iconAsset: 'assets/images/dino/gifs/DinoSprites_vita.gif',
      value: 'vita',
    ),
    ShopItem(
      id: 'viet',
      name: 'Viet',
      description: 'Red guardian',
      price: 1500,
      type: ShopItemType.skin,
      iconAsset: 'assets/images/dino/gifs/DinoSprites_viet.gif',
      value: 'viet',
    ),
  ];

  static const List<ShopItem> powerUps = [
    ShopItem(
      id: 'shield',
      name: 'Shield',
      description: 'Protects from one hit',
      price: 100,
      type: ShopItemType.powerUp,
      iconAsset: '', // Using Material Icons
      value: 'shield',
    ),
    ShopItem(
      id: 'speed',
      name: 'Speed Boost',
      description: 'Run faster for 5s',
      price: 150,
      type: ShopItemType.powerUp,
      iconAsset: '',
      value: 'speedBoost',
    ),
    ShopItem(
      id: 'magnet',
      name: 'Magnet',
      description: 'Attract coins for 10s',
      price: 200,
      type: ShopItemType.powerUp,
      iconAsset: '',
      value: 'magnet',
    ),
    ShopItem(
      id: 'double_jump',
      name: 'Double Jump',
      description: 'Jump twice in air',
      price: 250,
      type: ShopItemType.powerUp,
      iconAsset: '',
      value: 'doubleJump',
    ),
  ];
}
