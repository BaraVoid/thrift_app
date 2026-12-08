import 'package:flutter/material.dart';
import 'add_product.dart';
import 'favorites.dart';

class OrderHistoryAndTracking extends StatefulWidget {
  const OrderHistoryAndTracking({super.key});

  @override
  State<OrderHistoryAndTracking> createState() =>
      _OrderHistoryAndTrackingState();
}

class _OrderHistoryAndTrackingState extends State<OrderHistoryAndTracking>
    with SingleTickerProviderStateMixin {
  static const Color bgColor = Color(0xFFF8F6F0);
  static const Color primaryGreen = Color(0xFF2F3E33);
  static const Color cardBg = Colors.white;
  static const Color textDark = Color(0xFF1C1C1E);
  static const Color textMuted = Color(0xFF8E8E93);
  static const Color tabBg = Color(0xFFEBE8DF);
  static const Color badgeGreenBg = Color(0xFFE2EBE0);
  static const Color badgeGreenText = Color(0xFF3F6244);
  static const Color bottomBarBorder = Color(0xFFDDDCD5);

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // M09: TabController untuk mengelola TabBar Buyer / Seller
  late TabController _tabController;
  int _selectedTab = 0;
  int _currentBottomNav = 3;

  // M11: FilterChip status pesanan
  String _selectedOrderStatus = 'All';
  final List<String> _orderStatuses = ['All', 'In Transit', 'Delivered'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _selectedTab = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    // M10: ListenableBuilder mendengarkan perubahan listing baru dari AddProduct
    return ListenableBuilder(
      listenable: thriftStore,
      builder: (context, _) {
        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: bgColor,
          // M09: Drawer navigasi cepat
          endDrawer: _buildDrawer(context),
          body: SafeArea(
            child: Column(
              children: [
                if (!isLandscape)
                  Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    alignment: Alignment.centerRight,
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

                // Orders Content dengan LayoutBuilder (M07)
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bool isWide =
                          constraints.maxWidth >= 650 || isLandscape;

                      return SingleChildScrollView(
                        padding: const EdgeInsets.only(
                          top: 8,
                          right: 20,
                          bottom: 12,
                          left: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          if (Navigator.canPop(context)) {
                                            Navigator.pop(context);
                                          }
                                        },
                                        child: Container(
                                          width: 36,
                                          height: 36,
                                          margin:
                                              const EdgeInsets.only(right: 10),
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.chevron_left,
                                              color: textDark, size: 22),
                                        ),
                                      ),
                                      const Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Your Orders',
                                              style: TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.bold,
                                                color: textDark,
                                              ),
                                            ),
                                            SizedBox(height: 2),
                                            Text(
                                              'Track every piece, from closet to closet.',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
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
                                ),

                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const Favorites(),
                                          ),
                                        );
                                      },
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: textMuted.withValues(
                                                      alpha: 0.3)),
                                            ),
                                            child: const Icon(
                                              Icons.favorite_border,
                                              size: 18,
                                              color: textDark,
                                            ),
                                          ),
                                          if (thriftStore
                                              .favoriteItems.isNotEmpty)
                                            Positioned(
                                              top: 0,
                                              right: 0,
                                              child: Container(
                                                width: 9,
                                                height: 9,
                                                decoration: const BoxDecoration(
                                                  color: Color(0xFFC86A4B),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () => _scaffoldKey.currentState
                                          ?.openEndDrawer(),
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.menu,
                                            size: 18, color: textDark),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // M09: TabBar Buyer / Seller dengan desain pill Figma
                            Container(
                              height: 40,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: tabBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: TabBar(
                                controller: _tabController,
                                indicator: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                indicatorSize: TabBarIndicatorSize.tab,
                                dividerColor: Colors.transparent,
                                labelColor: textDark,
                                unselectedLabelColor: textMuted,
                                labelStyle: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                onTap: (idx) =>
                                    setState(() => _selectedTab = idx),
                                tabs: [
                                  const Tab(text: 'Buyer'),
                                  Tab(
                                      text:
                                          'Seller (${thriftStore.sellerListings.length})'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            if (_selectedTab == 0) ...[
                              // M11: FilterChip Selection Control untuk menyaring status pesanan
                              SizedBox(
                                height: 34,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _orderStatuses.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 8),
                                  itemBuilder: (context, idx) {
                                    final status = _orderStatuses[idx];
                                    final active =
                                        _selectedOrderStatus == status;
                                    return FilterChip(
                                      label: Text(
                                        status,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              active ? Colors.white : textDark,
                                        ),
                                      ),
                                      selected: active,
                                      showCheckmark: false,
                                      selectedColor: primaryGreen,
                                      backgroundColor: Colors.white,
                                      side: BorderSide(
                                        color: active
                                            ? primaryGreen
                                            : const Color(0xFFE5E2D9),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      onSelected: (_) {
                                        setState(
                                            () => _selectedOrderStatus = status);
                                      },
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),

                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (_selectedOrderStatus == 'All' ||
                                        _selectedOrderStatus == 'In Transit')
                                      Expanded(
                                          flex: 6,
                                          child: _buildActiveTrackingCard()),
                                    if (_selectedOrderStatus == 'All')
                                      const SizedBox(width: 16),
                                    if (_selectedOrderStatus == 'All' ||
                                        _selectedOrderStatus == 'Delivered')
                                      Expanded(
                                          flex: 5,
                                          child: _buildOrderHistorySection()),
                                  ],
                                )
                              else ...[
                                if (_selectedOrderStatus == 'All' ||
                                    _selectedOrderStatus == 'In Transit') ...[
                                  _buildActiveTrackingCard(),
                                  const SizedBox(height: 20),
                                ],
                                if (_selectedOrderStatus == 'All' ||
                                    _selectedOrderStatus == 'Delivered')
                                  _buildOrderHistorySection(),
                              ],
                            ] else ...[
                              // Tab Seller: Menampilkan item yang baru dipublish dari AddProduct (M10)
                              _buildSellerListingsSection(),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Navigation Bar (M09)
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

  Widget _buildDrawer(BuildContext context) {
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
                  child: Icon(Icons.local_shipping, color: primaryGreen, size: 24),
                ),
                SizedBox(height: 10),
                Text(
                  'ThriftMate Orders',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Buyer & Seller Activity',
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
            leading: const Icon(Icons.local_mall, color: primaryGreen),
            title: const Text('Your Orders'),
            onTap: () => Navigator.pop(context),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.favorite_border, color: textDark),
            title: const Text('Your Favorites'),
            trailing: Text('${thriftStore.favoriteItems.length}'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const Favorites()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSellerListingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Active Closet Listings',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        const SizedBox(height: 10),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: thriftStore.sellerListings.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = thriftStore.sellerListings[index];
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
                      item['image'] ?? '',
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'] ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item['brand']} • ${item['condition']} • ${item['price']}',
                          style: const TextStyle(fontSize: 12, color: textMuted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item['negotiable'] ?? '',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: badgeGreenText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeGreenBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item['status'] ?? 'ACTIVE',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: badgeGreenText,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActiveTrackingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryGreen.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=500',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ORDER #TM10281',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Olive Linen Work Jacket',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Rp 203.000 total',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textDark,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeGreenBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'IN TRANSIT',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeGreenText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.local_shipping_outlined,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'J&T Regular • JP0129847612',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      Text(
                        'Estimated Oct 3–4 • South Jakarta Hub',
                        style: TextStyle(
                          fontSize: 11,
                          color: textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tracking number JP0129847612 copied!'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: const Icon(Icons.copy_outlined,
                      size: 16, color: textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildTimelineStep(
            title: 'Packed',
            subtitle: 'Seller packed your item',
            time: 'Oct 1 • 10:24',
            isCompleted: true,
            isLast: false,
          ),
          _buildTimelineStep(
            title: 'Shipped',
            subtitle: 'J&T picked up the parcel',
            time: 'Oct 1 • 17:40',
            isCompleted: true,
            isLast: false,
          ),
          _buildTimelineStep(
            title: 'Delivered',
            subtitle: 'Estimated arrival',
            time: 'Oct 3–4',
            isCompleted: false,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Order History',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        const SizedBox(height: 10),
        Container(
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
                  'https://images.unsplash.com/photo-1583496661160-fb5886a0aaaa?w=500',
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pleated Midi Skirt',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Delivered Sep 18 • Rp 138.000',
                      style: TextStyle(
                        fontSize: 12,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Text(
                'DELIVERED',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: badgeGreenText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineStep({
    required String title,
    required String subtitle,
    required String time,
    required bool isCompleted,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted ? primaryGreen : Colors.white,
                border: Border.all(
                  color: isCompleted
                      ? primaryGreen
                      : textMuted.withValues(alpha: 0.5),
                  width: 2,
                ),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 32,
                color:
                    isCompleted ? primaryGreen : textMuted.withValues(alpha: 0.3),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isCompleted ? textDark : textMuted,
                    ),
                  ),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 11,
                      color: isCompleted
                          ? textMuted
                          : textMuted.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: textMuted),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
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
        } else if (index == 4) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const Favorites(),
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