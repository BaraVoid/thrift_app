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
      'size': 'L',
      'price': 'Rp 165.000',
      'condition': '90%',
      'status': 'ACTIVE',
      'negotiable': 'Open to Offers',
      'image': 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=500',
    },
  ];

  final List<ItemMap> orders = [
    {
      'id': 'TM10281',
      'title': 'Olive Linen Work Jacket',
      'brandSize': 'MUJI • M',
      'price': 'Rp 203.000 total',
      'status': 'IN TRANSIT',
      'courier': 'J&T Regular',
      'trackingNumber': 'JP0129847612',
      'eta': 'Estimated Oct 3–4 • South Jakarta Hub',
      'date': 'Oct 1',
      'image': 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=500',
      'stepsCompleted': 2,
      'note': 'Parcel sorted at South Jakarta Hub.',
    },
    {
      'id': 'TM10194',
      'title': 'Pleated Midi Skirt',
      'brandSize': 'UNIQLO • S',
      'price': 'Rp 138.000',
      'status': 'DELIVERED',
      'courier': 'J&T Regular',
      'trackingNumber': 'JP0129112204',
      'eta': 'Delivered Sep 18',
      'date': 'Sep 18',
      'image': 'https://images.unsplash.com/photo-1583496661160-fb5886a0aaaa?w=500',
      'stepsCompleted': 3,
      'note': 'Received by buyer in good condition.',
    },
  ];

  String _formatRupiah(int amount) {
    final String digits = amount.toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

  void togglePriceDropAlert(bool value) {
    priceDropAlert = value;
    notifyListeners();
  }

  void removeFavoriteItem(ItemMap item) {
    favoriteItems.remove(item);
    notifyListeners();
  }

  void restoreFavoriteItem(ItemMap item, int index) {
    final int safeIndex = index.clamp(0, favoriteItems.length);
    favoriteItems.insert(safeIndex, item);
    notifyListeners();
  }

  void addSellerListing(StringMap newItem) {
    sellerListings.insert(0, newItem);
    notifyListeners();
  }

  void removeSellerListing(StringMap item) {
    sellerListings.remove(item);
    notifyListeners();
  }

  void restoreSellerListing(StringMap item, int index) {
    final int safeIndex = index.clamp(0, sellerListings.length);
    sellerListings.insert(safeIndex, item);
    notifyListeners();
  }

  void toggleSellerListingStatus(StringMap item) {
    item['status'] = item['status'] == 'ACTIVE' ? 'PAUSED' : 'ACTIVE';
    notifyListeners();
  }

  void addOrderFromFavorite(ItemMap item) {
    final int nextNum = 10282 + orders.length;
    final int total = (item['priceNum'] as int) + 18000;
    orders.insert(0, {
      'id': 'TM$nextNum',
      'title': item['title'] as String,
      'brandSize': item['brandSize'] as String,
      'price': '${_formatRupiah(total)} total',
      'status': 'IN TRANSIT',
      'courier': 'J&T Regular',
      'trackingNumber': 'JP012985$nextNum',
      'eta': 'Estimated 2–3 days • Seller packing',
      'date': 'Today',
      'image': item['image'] as String,
      'stepsCompleted': 1,
      'note': 'Order placed via Favorites checkout (+Rp 18.000 shipping).',
    });
    notifyListeners();
  }

  void updateOrderStatus(String orderId, String newStatus) {
    final int index = orders.indexWhere((o) => o['id'] == orderId);
    if (index == -1) return;
    orders[index]['status'] = newStatus;
    orders[index]['stepsCompleted'] = newStatus == 'DELIVERED' ? 3 : 2;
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
  static const Color fieldBorderColor = Color(0xFFE5E2D9);
  static const Color dangerRed = Color(0xFFC84B4B);

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _currentBottomNav = 4;
  int _currentBannerIndex = 0;
  final PageController _bannerController = PageController();

  String _selectedCategoryFilter = 'All';
  String _selectedSort = 'Recently saved';
  String? _viewModeOverride;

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

  void _showFeedbackSnackBar(
    String message, {
    SnackBarAction? action,
    IconData icon = Icons.check_circle_outline,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: textDark,
          duration: const Duration(seconds: 3),
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
          action: action,
        ),
      );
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

  Future<void> _confirmRemoveFavorite(ItemMap item) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Remove from favorites?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Remove "${item['title']}" from your saved list? You can undo right after.',
          style: const TextStyle(fontSize: 14, color: textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel', style: TextStyle(color: textMuted)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: dangerRed),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final int originalIndex = thriftStore.favoriteItems.indexOf(item);
    thriftStore.removeFavoriteItem(item);

    _showFeedbackSnackBar(
      '${item['title']} removed from favorites',
      icon: Icons.delete_outline,
      action: SnackBarAction(
        label: 'UNDO',
        textColor: const Color(0xFFB8E2BA),
        onPressed: () => thriftStore.restoreFavoriteItem(item, originalIndex),
      ),
    );
  }

  void _showItemDetailSheet(ItemMap item) {
    final String oldPrice = item['oldPrice'] as String;
    bool isProcessing = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: const BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5D2C9),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: _buildNetworkImage(
                        item['image'] as String,
                        width: 96,
                        height: 96,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['brandSize'] as String,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: textMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item['title'] as String,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: bannerBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${item['category']} • ${item['condition']}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: primaryGreen,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                item['price'] as String,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: textDark,
                                ),
                              ),
                              if (oldPrice.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Text(
                                  oldPrice,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: textMuted,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: fieldBorderColor),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.eco_outlined, color: primaryGreen, size: 18),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Shipping estimate Rp 18.000 via J&T Regular. Every preloved piece extends garment life.',
                          style: TextStyle(fontSize: 12, color: textMuted),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: isProcessing
                          ? null
                          : () {
                              Navigator.pop(sheetContext);
                              _showFeedbackSnackBar(
                                'Link copied for "${item['title']}"',
                                icon: Icons.link,
                              );
                            },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryGreen,
                        side: const BorderSide(color: primaryGreen),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: const Text('Share'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: isProcessing
                            ? null
                            : () async {
                                setSheetState(() => isProcessing = true);
                                await Future.delayed(
                                  const Duration(milliseconds: 850),
                                );
                                if (!mounted || !sheetContext.mounted) return;
                                thriftStore.addOrderFromFavorite(item);
                                Navigator.pop(sheetContext);
                                _showFeedbackSnackBar(
                                  'Order placed for ${item['title']}!',
                                  icon: Icons.local_mall_outlined,
                                  action: SnackBarAction(
                                    label: 'VIEW',
                                    textColor: const Color(0xFFB8E2BA),
                                    onPressed: () {
                                      if (!mounted) return;
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const OrderHistoryAndTracking(),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: isProcessing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Checkout Now',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Center(
                  child: TextButton.icon(
                    onPressed: isProcessing
                        ? null
                        : () {
                            Navigator.pop(sheetContext);
                            _confirmRemoveFavorite(item);
                          },
                    style: TextButton.styleFrom(foregroundColor: dangerRed),
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text('Remove from favorites'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNetworkImage(
    String url, {
    required double width,
    required double height,
  }) {
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: width,
          height: height,
          color: const Color(0xFFEEECE5),
          alignment: Alignment.center,
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: primaryGreen,
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: const Color(0xFFEEECE5),
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: textMuted,
          size: 24,
        ),
      ),
    );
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
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddProduct()),
              );
            },
            backgroundColor: primaryGreen,
            foregroundColor: Colors.white,
            tooltip: 'Sell a preloved item',
            icon: const Icon(Icons.add),
            label: const Text(
              'Sell Item',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            bottom: false,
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
                            Icon(
                              Icons.signal_cellular_alt,
                              size: 16,
                              color: textDark,
                            ),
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
                  height: isLandscape ? 46 : 52,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton.filled(
                        tooltip: 'Back',
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: textDark,
                          fixedSize: const Size(38, 38),
                          padding: EdgeInsets.zero,
                        ),
                        icon: const Icon(Icons.chevron_left, size: 22),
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
                              IconButton.filled(
                                tooltip: 'Saved items summary',
                                onPressed: () {
                                  final int totalVal = thriftStore.favoriteItems
                                      .fold(
                                    0,
                                    (sum, item) =>
                                        sum + (item['priceNum'] as int),
                                  );
                                  _showFeedbackSnackBar(
                                    '${thriftStore.favoriteItems.length} saved items (total Rp ${(totalVal ~/ 1000)}k)',
                                    icon: Icons.favorite_outline,
                                  );
                                },
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: textDark,
                                  fixedSize: const Size(38, 38),
                                  padding: EdgeInsets.zero,
                                ),
                                icon:
                                    const Icon(Icons.favorite_border, size: 20),
                              ),
                              if (thriftStore.favoriteItems.isNotEmpty)
                                Positioned(
                                  right: -2,
                                  top: -2,
                                  child: IgnorePointer(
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
                                ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            tooltip: 'Open menu',
                            onPressed: () =>
                                _scaffoldKey.currentState?.openEndDrawer(),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: textDark,
                              fixedSize: const Size(38, 38),
                              padding: EdgeInsets.zero,
                            ),
                            icon: const Icon(Icons.menu, size: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bool useGrid = _viewModeOverride != null
                          ? _viewModeOverride == 'grid'
                          : (constraints.maxWidth >= 600 || isLandscape);
                      final String activeMode = useGrid ? 'grid' : 'list';

                      return SingleChildScrollView(
                        padding: EdgeInsets.only(
                          left: screenWidth > 900 ? screenWidth * 0.08 : 20,
                          right: screenWidth > 900 ? screenWidth * 0.08 : 20,
                          top: 12,
                          bottom: 92,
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
                                        () => _currentBannerIndex = idx,
                                      );
                                    },
                                    itemBuilder: (context, index) {
                                      final tip = _bannerTips[index];
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          left: 14,
                                          right: 70,
                                          top: 10,
                                          bottom: 14,
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              tip['icon'] as IconData,
                                              color: primaryGreen,
                                              size: 22,
                                            ),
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
                                    child: Tooltip(
                                      message: 'Toggle price drop alerts',
                                      child: Transform.scale(
                                        scale: 0.78,
                                        child: Switch(
                                          value: thriftStore.priceDropAlert,
                                          activeThumbColor: Colors.white,
                                          activeTrackColor: primaryGreen,
                                          onChanged: (val) {
                                            thriftStore
                                                .togglePriceDropAlert(val);
                                            _showFeedbackSnackBar(
                                              val
                                                  ? 'Price drop alerts enabled'
                                                  : 'Price drop alerts muted',
                                              icon: val
                                                  ? Icons
                                                      .notifications_active_outlined
                                                  : Icons
                                                      .notifications_off_outlined,
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 6,
                                    right: 14,
                                    child: Row(
                                      children: List.generate(
                                        _bannerTips.length,
                                        (dotIndex) {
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
                                                      alpha: 0.3,
                                                    ),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          );
                                        },
                                      ),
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
                                        color: isSelected
                                            ? Colors.white
                                            : textDark,
                                      ),
                                    ),
                                    selected: isSelected,
                                    showCheckmark: false,
                                    selectedColor: primaryGreen,
                                    backgroundColor: Colors.white,
                                    side: BorderSide(
                                      color: isSelected
                                          ? primaryGreen
                                          : fieldBorderColor,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    onSelected: (_) {
                                      setState(
                                        () => _selectedCategoryFilter = cat,
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: SegmentedButton<String>(
                                showSelectedIcon: false,
                                style: SegmentedButton.styleFrom(
                                  selectedBackgroundColor: primaryGreen,
                                  selectedForegroundColor: Colors.white,
                                  backgroundColor: Colors.white,
                                  foregroundColor: textDark,
                                  side: const BorderSide(
                                    color: fieldBorderColor,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                                segments: const [
                                  ButtonSegment<String>(
                                    value: 'list',
                                    icon: Icon(
                                      Icons.view_list_outlined,
                                      size: 17,
                                    ),
                                    label: Text('List View'),
                                  ),
                                  ButtonSegment<String>(
                                    value: 'grid',
                                    icon: Icon(
                                      Icons.grid_view_outlined,
                                      size: 17,
                                    ),
                                    label: Text('Grid View'),
                                  ),
                                ],
                                selected: {activeMode},
                                onSelectionChanged: (selection) {
                                  setState(
                                    () => _viewModeOverride = selection.first,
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
                                  tooltip: 'Sort favorites',
                                  onSelected: (value) {
                                    setState(() => _selectedSort = value);
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'Recently saved',
                                      child: Text(
                                        'Recently saved',
                                        style: TextStyle(fontSize: 13),
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'Price: Low to High',
                                      child: Text(
                                        'Price: Low to High',
                                        style: TextStyle(fontSize: 13),
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'Price: High to Low',
                                      child: Text(
                                        'Price: High to Low',
                                        style: TextStyle(fontSize: 13),
                                      ),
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
                                      const Icon(
                                        Icons.keyboard_arrow_down,
                                        size: 18,
                                        color: textMuted,
                                      ),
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
                                  border: Border.all(color: fieldBorderColor),
                                ),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.favorite_border,
                                      size: 36,
                                      color: textMuted,
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'No saved items in this category.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: textDark,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (_selectedCategoryFilter != 'All') ...[
                                      const SizedBox(height: 10),
                                      OutlinedButton(
                                        onPressed: () => setState(
                                          () => _selectedCategoryFilter = 'All',
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: primaryGreen,
                                          side: const BorderSide(
                                            color: primaryGreen,
                                          ),
                                        ),
                                        child:
                                            const Text('Show All Categories'),
                                      ),
                                    ],
                                  ],
                                ),
                              )
                            else if (useGrid)
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount:
                                      constraints.maxWidth >= 950 ? 3 : 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  mainAxisExtent:
                                      constraints.maxWidth >= 600 ? 290 : 274,
                                ),
                                itemCount: displayedItems.length,
                                itemBuilder: (context, index) =>
                                    _buildFavoriteGridCard(
                                  displayedItems[index],
                                  imageHeight:
                                      constraints.maxWidth >= 600 ? 128 : 106,
                                ),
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
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              height: isLandscape ? 54 : 72,
              padding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: isLandscape ? 4 : 8,
              ),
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
                    isLandscape: isLandscape,
                  ),
                  _buildNavItem(
                    icon: Icons.search,
                    label: 'Search',
                    index: 1,
                    isLandscape: isLandscape,
                  ),
                  _buildNavItem(
                    icon: Icons.add_circle_outline,
                    label: 'Sell',
                    index: 2,
                    isLandscape: isLandscape,
                  ),
                  _buildNavItem(
                    icon: Icons.local_mall_outlined,
                    label: 'Orders',
                    index: 3,
                    isLandscape: isLandscape,
                  ),
                  _buildNavItem(
                    icon: Icons.person_outline,
                    label: 'Profile',
                    index: 4,
                    isLandscape: isLandscape,
                  ),
                ],
              ),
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
                  builder: (context) => const OrderHistoryAndTracking(),
                ),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _buildNetworkImage(
              item['image'] as String,
              width: 84,
              height: 104,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item['brandSize'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: textMuted,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Share item',
                      onPressed: () {
                        _showFeedbackSnackBar(
                          'Link copied for "${item['title']}"',
                          icon: Icons.link,
                        );
                      },
                      style: IconButton.styleFrom(
                        foregroundColor: textMuted,
                        minimumSize: const Size(28, 28),
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.share_outlined, size: 17),
                    ),
                  ],
                ),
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
                  style: const TextStyle(fontSize: 12, color: textMuted),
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
                const SizedBox(height: 8),
                Row(
                  children: [
                    FilledButton.tonal(
                      onPressed: () => _showItemDetailSheet(item),
                      style: FilledButton.styleFrom(
                        backgroundColor: bannerBg,
                        foregroundColor: primaryGreen,
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 0,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'View',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _confirmRemoveFavorite(item),
                      style: TextButton.styleFrom(
                        foregroundColor: textMuted,
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.close, size: 14),
                      label: const Text(
                        'Remove',
                        style: TextStyle(fontSize: 12),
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

  Widget _buildFavoriteGridCard(ItemMap item, {required double imageHeight}) {
    final String oldPrice = item['oldPrice'] as String;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _buildNetworkImage(
              item['image'] as String,
              width: double.infinity,
              height: imageHeight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item['brandSize'] as String,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item['title'] as String,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item['condition'] as String,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: textMuted),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Flexible(
                child: Text(
                  item['price'] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                  ),
                ),
              ),
              if (oldPrice.isNotEmpty) ...[
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    oldPrice,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: textMuted,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () => _showItemDetailSheet(item),
                  style: FilledButton.styleFrom(
                    backgroundColor: bannerBg,
                    foregroundColor: primaryGreen,
                    minimumSize: const Size(0, 32),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'View',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Remove from favorites',
                onPressed: () => _confirmRemoveFavorite(item),
                style: IconButton.styleFrom(
                  foregroundColor: dangerRed,
                  minimumSize: const Size(32, 32),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.delete_outline, size: 18),
              ),
            ],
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
              builder: (context) => const OrderHistoryAndTracking(),
            ),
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