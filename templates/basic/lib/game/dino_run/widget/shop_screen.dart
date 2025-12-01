import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../common/player_data.dart';
import '../../common/shop_item.dart';
import '../../common/power_up_type.dart';
import 'menu_style.dart';
import '../style/game_icons.dart';

class ShopScreen extends StatefulWidget {
  static const id = 'ShopScreen';
  final ShopItemType initialTab;

  const ShopScreen({super.key, this.initialTab = ShopItemType.skin});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final initialIndex = widget.initialTab == ShopItemType.skin ? 0 : 1;
    _tabController =
        TabController(length: 2, vsync: this, initialIndex: initialIndex);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 32),
                      onPressed: () => context.go('/'),
                    ),
                    Text(
                      'SHOP',
                      style: DinoMenuStyle.titleStyle.copyWith(fontSize: 28),
                    ),
                    Consumer<PlayerData>(
                      builder: (_, playerData, __) {
                        debugPrint(
                            '🛒 [Shop] Building coin display. totalCoins=${playerData.totalCoins}');
                        return SmallGlassCard(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.monetization_on,
                                  color: DinoMenuStyle.accentColor, size: 24),
                              const SizedBox(width: 8),
                              Text(
                                '${playerData.totalCoins}',
                                style: DinoMenuStyle.buttonTextStyle
                                    .copyWith(fontSize: 20),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Tab Bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorSize: TabBarIndicatorSize.tab, // Ensure full width
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    color: DinoMenuStyle.accentColor,
                  ),
                  dividerColor: Colors.transparent, // Remove default divider
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  labelStyle: const TextStyle(
                    fontFamily: 'Audiowide',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  tabs: const [
                    Tab(text: 'SKINS'),
                    Tab(text: 'POWER-UPS'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildGrid(ShopInventory.skins),
                    _buildGrid(ShopInventory.powerUps),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(List<ShopItem> items) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.0,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildShopItemCard(context, item);
      },
    );
  }

  Widget _buildShopItemCard(BuildContext context, ShopItem item) {
    return Consumer<PlayerData>(
      builder: (context, playerData, child) {
        final isPurchased = item.isPurchased(playerData);
        final isSelected = item.isSelected(playerData);
        final canAfford = playerData.canPurchase(item.price);

        return GestureDetector(
          onTap: () {
            if (isPurchased) {
              if (item.type == ShopItemType.skin) {
                playerData.selectSkin(item.id);
              }
            } else {
              if (canAfford) {
                _showPurchaseDialog(context, item, playerData);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Not enough coins!',
                        style: TextStyle(fontFamily: 'Game')),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            }
          },
          child: SmallGlassCard(
            padding: const EdgeInsets.all(8),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: isSelected
                  ? BoxDecoration(
                      border: Border.all(
                          color: DinoMenuStyle.accentColor, width: 2),
                      borderRadius: BorderRadius.circular(12),
                      color: DinoMenuStyle.accentColor.withOpacity(0.1),
                    )
                  : null,
              child: Row(
                children: [
                  // Left: Icon or Image
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          _getItemColor(item).withOpacity(0.4),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: item.type == ShopItemType.skin
                        ? Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Image.asset(
                              item.iconAsset,
                              fit: BoxFit.contain,
                            ),
                          )
                        : Icon(
                            _getItemIcon(item),
                            size: 24,
                            color: _getItemColor(item),
                          ),
                  ),

                  const SizedBox(width: 8),

                  // Right: Info
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                            fontFamily: 'Audiowide',
                            fontSize: 13,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        if (isPurchased)
                          if (isSelected)
                            const Row(
                              children: [
                                Icon(Icons.check_circle,
                                    color: DinoMenuStyle.accentColor, size: 12),
                                SizedBox(width: 4),
                                Text(
                                  'SELECTED',
                                  style: TextStyle(
                                    fontFamily: 'Game',
                                    fontSize: 10,
                                    color: DinoMenuStyle.accentColor,
                                  ),
                                ),
                              ],
                            )
                          else
                            const Text(
                              'OWNED',
                              style: TextStyle(
                                fontFamily: 'Game',
                                fontSize: 10,
                                color: Colors.white54,
                              ),
                            )
                        else
                          Row(
                            children: [
                              const Icon(Icons.monetization_on,
                                  size: 10, color: DinoMenuStyle.accentColor),
                              const SizedBox(width: 2),
                              Text(
                                '${item.price}',
                                style: const TextStyle(
                                  fontFamily: 'Audiowide',
                                  fontSize: 12,
                                  color: DinoMenuStyle.accentColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showPurchaseDialog(
      BuildContext context, ShopItem item, PlayerData playerData) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: DinoMenuStyle.secondaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: DinoMenuStyle.primaryColor, width: 2),
        ),
        title: Text(
          'Purchase ${item.name}?',
          style: const TextStyle(
              color: Colors.white, fontFamily: 'Audiowide', fontSize: 20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.description,
              style: const TextStyle(color: Colors.white70, fontFamily: 'Game'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.monetization_on,
                    color: DinoMenuStyle.accentColor, size: 28),
                const SizedBox(width: 8),
                Text(
                  '${item.price}',
                  style: const TextStyle(
                    color: DinoMenuStyle.accentColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Audiowide',
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL',
                style:
                    TextStyle(color: Colors.white70, fontFamily: 'Audiowide')),
          ),
          ElevatedButton(
            onPressed: () {
              playerData.purchase(item.id, item.price);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Purchased ${item.name}!',
                      style: const TextStyle(fontFamily: 'Game')),
                  backgroundColor: DinoMenuStyle.primaryColor,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: DinoMenuStyle.accentColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('BUY',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontFamily: 'Audiowide')),
          ),
        ],
      ),
    );
  }

  IconData _getItemIcon(ShopItem item) {
    if (item.type == ShopItemType.powerUp) {
      // Find the PowerUpType that matches the item value
      final type = PowerUpType.values.firstWhere(
        (e) => e.toString().split('.').last == item.value,
        orElse: () => PowerUpType.shield,
      );
      return PowerUpConfig.get(type).icon;
    } else {
      return Icons.pets; // Dino icon for skins
    }
  }

  Color _getItemColor(ShopItem item) {
    if (item.type == ShopItemType.powerUp) {
      // Find the PowerUpType that matches the item value
      final type = PowerUpType.values.firstWhere(
        (e) => e.toString().split('.').last == item.value,
        orElse: () => PowerUpType.shield,
      );
      return PowerUpConfig.get(type).color;
    } else {
      // Default colors for known skins if GameIcons doesn't handle them yet
      switch (item.id) {
        case 'tard':
          return const Color(0xFF4CAF50); // Green
        case 'doux':
          return const Color(0xFFFFEB3B); // Yellow
        case 'mort':
          return const Color(0xFFF44336); // Red
        case 'vita':
          return const Color(0xFF2196F3); // Blue
        case 'viet':
          return const Color(0xFFE91E63); // Pink/Magenta
        default:
          return GameIcons.getSkinColor(item.id);
      }
    }
  }
}
