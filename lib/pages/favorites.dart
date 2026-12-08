import 'package:flutter/material.dart';
import 'add_product.dart';
import 'order_history_tracking.dart';

typedef ItemMap = Map<String, dynamic>;
typedef StringMap = Map<String, String>;

class ThriftStore extends ChangeNotifier {
  bool priceDropAlert = true;

  final List<ItemMap> favoriteItems = [
    {
      'brandSize': 'MUJI • M',
      'title': 'Linen Work Jacket',
      'category': 'Outerwear',
      'condition': '90% Good',
      'price': 'Rp 185k',
      'priceNum': 185000,
      'oldPrice': '',
      'image': 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=500',
    },
    {
      'brandSize': 'UNIQLO • S',
      'title': 'Pleated Midi Skirt',
      'category': 'Bottoms',
      'condition': 'Like New',
      'price': 'Rp 120k',
      'priceNum': 120000,
      'oldPrice': '',
      'image': 'https://images.unsplash.com/photo-1583496661160-fb5886a0aaaa?w=500',
    },
    {
      'brandSize': 'POLO • L',
      'title': 'Vintage Rugby Polo',
      'category': 'Tops',
      'condition': '80% Good',
      'price': 'Rp 210k',
      'priceNum': 210000,
      'oldPrice': '',
      'image': 'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=500',
    },
    {
      'brandSize': 'BAGGU • One size',
      'title': 'Canvas City Tote',
      'category': 'Bags',
      'condition': '90% Good',
      'price': 'Rp 95k',
      'priceNum': 95000,
      'oldPrice': 'Rp 110k',
      'image': 'https://images.unsplash.com/photo-1544816155-12df9643f363?w=500',
    },
  ];

  final List<StringMap> sellerListings = [
    {
      'title': 'Vintage Corduroy Overshirt',
      'brand': 'Uniqlo',
      'category': 'Outerwear',
      'price': 'Rp 165.000',
      'condition': '90%',
      'status': 'ACTIVE',
      'negotiable': 'Open to Offers',
      'image': 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=500',
    },
  ];

  void togglePriceDropAlert(bool value) {
    priceDropAlert = value;
    notifyListeners();
  }

  void removeFavoriteItem(ItemMap item) {
    favoriteItems.remove(item);
    notifyListeners();
  }

  void addSellerListing(StringMap newItem) {
    sellerListings.insert(0, newItem);
    notifyListeners();
  }
}

final ThriftStore thriftStore = ThriftStore();

class Favorites extends StatefulWidget {
  const Favorites({super.key});

  @override
  State<Favorites> createState() => _FavoritesState();
}

class _FavoritesState extends State<Favorites> {
  static const Color bgColor = Color(0xFFF8F6F0);
  static const Color cardBg = Colors.white;
  static const Color primaryGreen = Color(0xFF2F3E33);
  static const Color bannerBg = Color(0xFFE2EBE0);
  static const Color textDark = Color(0xFF1C1C1E);
  static const Color textMuted = Color(0xFF8E8E93);
  static const Color bottomBarBorder = Color(0xFFDDDCD5);

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _currentBottomNav = 4;
  int _currentBannerIndex = 0;
  final PageController _bannerController = PageController();

  String _selectedCategoryFilter = 'All';
  String _selectedSort = 'Recently saved';
  final List<String> _categoryFilters = [
    'All',
    'Outerwear',
    'Tops',
    'Bottoms',
    'Bags'
  ];

  final List<ItemMap> _bannerTips = [
    {
      'icon': Icons.favorite_border,
      'title': 'Good finds are worth keeping.',
      'subtitle': "We'll let you know when a price drops.",
    },
    {
      'icon': Icons.local_offer_outlined,
      'title': 'Bundle & save on shipping.',
      'subtitle': 'Buy 2+ pieces from the same closet for discounts.',
    },
    {
      'icon': Icons.eco_outlined,
      'title': 'Circular fashion matters.',
      'subtitle': 'Every preloved piece saves water and carbon.',
    },
  ];

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  List<ItemMap> _getFilteredAndSortedItems() {
    final List<ItemMap> list = thriftStore.favoriteItems.where((item) {
      if (_selectedCategoryFilter == 'All') return true;
      return item['category'] == _selectedCategoryFilter;
    }).toList();

    if (_selectedSort == 'Price: Low to High') {
      list.sort(
          (a, b) => (a['priceNum'] as int).compareTo(b['priceNum'] as int));
    } else if (_selectedSort == 'Price: High to Low') {
      list.sort(
          (a, b) => (b['priceNum'] as int).compareTo(a['priceNum'] as int));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return ListenableBuilder(
      listenable: thriftStore,
      builder: (context, _) {
        final displayedItems = _getFilteredAndSortedItems();

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: bgColor,
          endDrawer: _buildAppDrawer(context),
          body: SafeArea(
            child: Column(
              children: [
                if (!isLandscape)
                  Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '9:41',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: textDark,
                          ),
                        ),
                        Row(
                          children: [
                            Icon(Icons.signal_cellular_alt,
                                size: 16, color: textDark),
                            SizedBox(width: 4),
                            Icon(Icons.wifi, size: 16, color: textDark),
                            SizedBox(width: 4),
                            Icon(Icons.battery_full, size: 16, color: textDark),
                          ],
                        ),
                      ],
                    ),
                  ),

                Container(
                  height: isLandscape ? 44 : 52,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.chevron_left,
                              color: textDark, size: 24),
                        ),
                      ),
                      const Text(
                        'Your Favorites',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: textDark,
                          letterSpacing: -0.4,
                        ),
                      ),
                      Row(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.favorite_border,
                                    color: textDark, size: 20),
                              ),
                              if (thriftStore.favoriteItems.isNotEmpty)
                                Positioned(
                                  right: -2,
                                  top: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: primaryGreen,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${thriftStore.favoriteItems.length}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () =>
                                _scaffoldKey.currentState?.openEndDrawer(),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.menu,
                                  color: textDark, size: 20),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bool useGrid =
                          constraints.maxWidth >= 600 || isLandscape;

                      return SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal:
                              screenWidth > 900 ? screenWidth * 0.08 : 20,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 82,
                              decoration: BoxDecoration(
                                color: bannerBg,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Stack(
                                children: [
                                  PageView.builder(
                                    controller: _bannerController,
                                    itemCount: _bannerTips.length,
                                    onPageChanged: (idx) {
                                      setState(
                                          () => _currentBannerIndex = idx);
                                    },
                                    itemBuilder: (context, index) {
                                      final tip = _bannerTips[index];
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                            left: 14,
                                            right: 70,
                                            top: 10,
                                            bottom: 14),
                                        child: Row(
                                          children: [
                                            Icon(tip['icon'] as IconData,
                                                color: primaryGreen, size: 22),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    tip['title'] as String,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: textDark,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    tip['subtitle'] as String,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: textMuted,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  Positioned(
                                    top: 6,
                                    right: 10,
                                    child: Transform.scale(
                                      scale: 0.78,
                                      child: Switch(
                                        value: thriftStore.priceDropAlert,
                                        activeThumbColor: Colors.white,
                                        activeTrackColor: primaryGreen,
                                        onChanged: (val) {
                                          thriftStore.togglePriceDropAlert(val);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(val
                                                  ? 'Price drop alerts enabled'
                                                  : 'Price drop alerts muted'),
                                              duration:
                                                  const Duration(seconds: 1),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 6,
                                    right: 14,
                                    child: Row(
                                      children: List.generate(
                                          _bannerTips.length, (dotIndex) {
                                        bool active =
                                            _currentBannerIndex == dotIndex;
                                        return Container(
                                          width: active ? 12 : 5,
                                          height: 5,
                                          margin:
                                              const EdgeInsets.only(left: 4),
                                          decoration: BoxDecoration(
                                            color: active
                                                ? primaryGreen
                                                : primaryGreen.withValues(
                                                    alpha: 0.3),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),

                            SizedBox(
                              height: 36,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _categoryFilters.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, idx) {
                                  final cat = _categoryFilters[idx];
                                  final isSelected =
                                      _selectedCategoryFilter == cat;
                                  return FilterChip(
                                    label: Text(
                                      cat,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            isSelected ? Colors.white : textDark,
                                      ),
                                    ),
                                    selected: isSelected,
                                    showCheckmark: false,
                                    selectedColor: primaryGreen,
                                    backgroundColor: Colors.white,
                                    side: BorderSide(
                                      color: isSelected
                                          ? primaryGreen
                                          : const Color(0xFFE5E2D9),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    onSelected: (_) {
                                      setState(
                                          () => _selectedCategoryFilter = cat);
                                    },
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 14),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${displayedItems.length} saved pieces',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: textDark,
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  initialValue: _selectedSort,
                                  color: Colors.white,
                                  onSelected: (value) {
                                    setState(() => _selectedSort = value);
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'Recently saved',
                                      child: Text('Recently saved',
                                          style: TextStyle(fontSize: 13)),
                                    ),
                                    PopupMenuItem(
                                      value: 'Price: Low to High',
                                      child: Text('Price: Low to High',
                                          style: TextStyle(fontSize: 13)),
                                    ),
                                    PopupMenuItem(
                                      value: 'Price: High to Low',
                                      child: Text('Price: High to Low',
                                          style: TextStyle(fontSize: 13)),
                                    ),
                                  ],
                                  child: Row(
                                    children: [
                                      Text(
                                        _selectedSort,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: textMuted,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.keyboard_arrow_down,
                                          size: 18, color: textMuted),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            if (displayedItems.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: cardBg,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Text(
                                  'No saved items in this category.',
                                  textAlign: TextAlign.center,
                                  style:
                                      TextStyle(color: textMuted, fontSize: 13),
                                ),
                              )
                            else if (useGrid)
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  mainAxisExtent: 150,
                                ),
                                itemCount: displayedItems.length,
                                itemBuilder: (context, index) =>
                                    _buildFavoriteCard(displayedItems[index]),
                              )
                            else
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: displayedItems.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) =>
                                    _buildFavoriteCard(displayedItems[index]),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                Container(
                  height: isLandscape ? 54 : 72,
                  padding: EdgeInsets.symmetric(
                      horizontal: 14, vertical: isLandscape ? 4 : 8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: bottomBarBorder, width: 1.0),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildNavItem(
                          icon: Icons.home_outlined,
                          label: 'Home',
                          index: 0,
                          isLandscape: isLandscape),
                      _buildNavItem(
                          icon: Icons.search,
                          label: 'Search',
                          index: 1,
                          isLandscape: isLandscape),
                      _buildNavItem(
                          icon: Icons.add_circle_outline,
                          label: 'Sell',
                          index: 2,
                          isLandscape: isLandscape),
                      _buildNavItem(
                          icon: Icons.local_mall_outlined,
                          label: 'Orders',
                          index: 3,
                          isLandscape: isLandscape),
                      _buildNavItem(
                          icon: Icons.person_outline,
                          label: 'Profile',
                          index: 4,
                          isLandscape: isLandscape),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: bgColor,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: primaryGreen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 24,
                  child: Icon(Icons.eco, color: primaryGreen, size: 26),
                ),
                SizedBox(height: 10),
                Text(
                  'ThriftMate Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Circular Fashion Marketplace',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline, color: textDark),
            title: const Text('List an Item (Sell)'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddProduct()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.local_mall_outlined, color: textDark),
            title: const Text('Order History & Tracking'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const OrderHistoryAndTracking()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.favorite, color: primaryGreen),
            title: const Text('Your Favorites'),
            trailing: Text('${thriftStore.favoriteItems.length}'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteCard(ItemMap item) {
    final String oldPrice = item['oldPrice'] as String;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              item['image'] as String,
              width: 85,
              height: 85,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item['brandSize'] as String,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: textMuted,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item['title'] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item['condition'] as String,
                  style: const TextStyle(
                    fontSize: 12,
                    color: textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      item['price'] as String,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                    if (oldPrice.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(
                        oldPrice,
                        style: const TextStyle(
                          fontSize: 12,
                          color: textMuted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Text(
                          'View item',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: textDark,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward, size: 12, color: textDark),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => thriftStore.removeFavoriteItem(item),
                      child: const Row(
                        children: [
                          Icon(Icons.close, size: 13, color: textMuted),
                          SizedBox(width: 2),
                          Text(
                            'Remove',
                            style: TextStyle(
                              fontSize: 12,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isLandscape,
  }) {
    bool isSelected = _currentBottomNav == index;
    return GestureDetector(
      onTap: () {
        if (index == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddProduct()),
          );
        } else if (index == 3) {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const OrderHistoryAndTracking()),
          );
        } else {
          setState(() => _currentBottomNav = index);
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? textDark : textMuted,
            size: isLandscape ? 19 : 22,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: isLandscape ? 10 : 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? textDark : textMuted,
            ),
          ),
        ],
      ),
    );
  }
}