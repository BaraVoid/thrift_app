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
  static const Color fieldBorderColor = Color(0xFFE5E2D9);
  static const Color warningBg = Color(0xFFFBF0E7);
  static const Color warningText = Color(0xFFC86A4B);
  static const Color dangerRed = Color(0xFFC84B4B);

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late TabController _tabController;
  int _selectedTab = 0;
  int _currentBottomNav = 3;

  String _selectedOrderStatus = 'All';
  final List<String> _orderStatuses = ['All', 'In Transit', 'Delivered'];
  String _trackingViewMode = 'detailed';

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
          child: const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: primaryGreen,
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
          size: 20,
        ),
      ),
    );
  }

  Future<void> _confirmMarkDelivered(ItemMap order) async {
    bool isUpdating = false;
    final String orderId = order['id'] as String;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text(
            'Confirm delivery?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Mark "${order['title']}" (#$orderId) as received and complete this order?',
            style: const TextStyle(fontSize: 14, color: textMuted),
          ),
          actions: [
            TextButton(
              onPressed:
                  isUpdating ? null : () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel', style: TextStyle(color: textMuted)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: primaryGreen),
              onPressed: isUpdating
                  ? null
                  : () async {
                      setDialogState(() => isUpdating = true);
                      await Future.delayed(const Duration(milliseconds: 700));
                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext, true);
                    },
              child: isUpdating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Confirm'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    thriftStore.updateOrderStatus(orderId, 'DELIVERED');
    _showFeedbackSnackBar(
      'Order #$orderId marked as Delivered',
      icon: Icons.verified_outlined,
      action: SnackBarAction(
        label: 'UNDO',
        textColor: const Color(0xFFB8E2BA),
        onPressed: () => thriftStore.updateOrderStatus(orderId, 'IN TRANSIT'),
      ),
    );
  }

  Future<void> _showReportIssueDialog(ItemMap order) async {
    String selectedReason = 'Delayed delivery';
    const List<String> reasons = [
      'Delayed delivery',
      'Item not as described',
      'Damaged parcel',
    ];

    final bool? submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            'Report issue (#${order['id']})',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select the issue you experienced:',
                style: TextStyle(fontSize: 13, color: textMuted),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: reasons
                    .map(
                      (reason) => ChoiceChip(
                        label: Text(
                          reason,
                          style: TextStyle(
                            fontSize: 12,
                            color: selectedReason == reason
                                ? Colors.white
                                : textDark,
                          ),
                        ),
                        selected: selectedReason == reason,
                        showCheckmark: false,
                        selectedColor: primaryGreen,
                        backgroundColor: Colors.white,
                        onSelected: (_) =>
                            setDialogState(() => selectedReason = reason),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel', style: TextStyle(color: textMuted)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: warningText),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Submit Report'),
            ),
          ],
        ),
      ),
    );

    if (submitted == true && mounted) {
      _showFeedbackSnackBar(
        'Issue reported: "$selectedReason" (#${order['id']})',
        icon: Icons.support_agent_outlined,
      );
    }
  }

  Future<void> _confirmRemoveListing(StringMap item) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Remove listing?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Delete "${item['title']}" from your active closet listings?',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final int originalIndex = thriftStore.sellerListings.indexOf(item);
    thriftStore.removeSellerListing(item);
    _showFeedbackSnackBar(
      '${item['title']} deleted',
      icon: Icons.delete_outline,
      action: SnackBarAction(
        label: 'UNDO',
        textColor: const Color(0xFFB8E2BA),
        onPressed: () => thriftStore.restoreSellerListing(item, originalIndex),
      ),
    );
  }

  void _showOrderReceiptSheet(ItemMap order) {
    final String trackingNumber = order['trackingNumber'] as String;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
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
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD5D2C9),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order #${order['id']}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: textDark,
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
                      order['status'] as String,
                      style: const TextStyle(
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
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: fieldBorderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order['title'] as String,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${order['brandSize']} • ${order['price']}',
                      style: const TextStyle(fontSize: 13, color: textMuted),
                    ),
                    const Divider(height: 20, color: fieldBorderColor),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order['courier'] as String,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: textDark,
                              ),
                            ),
                            Text(
                              trackingNumber,
                              style: const TextStyle(
                                fontSize: 12,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Copy tracking number',
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _showFeedbackSnackBar(
                              'Tracking number $trackingNumber copied!',
                              icon: Icons.copy_outlined,
                            );
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: badgeGreenBg,
                            foregroundColor: primaryGreen,
                          ),
                          icon: const Icon(Icons.copy_outlined, size: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      order['note'] as String,
                      style: const TextStyle(fontSize: 12, color: textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showQuickTrackSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _QuickTrackSheet(
        onOpenReceipt: (order) {
          if (!mounted) return;
          _showOrderReceiptSheet(order);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return ListenableBuilder(
      listenable: thriftStore,
      builder: (context, _) {
        final List<ItemMap> inTransitOrders = thriftStore.orders
            .where((order) => order['status'] == 'IN TRANSIT')
            .toList();
        final List<ItemMap> deliveredOrders = thriftStore.orders
            .where((order) => order['status'] == 'DELIVERED')
            .toList();

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: bgColor,
          endDrawer: _buildDrawer(context),
          floatingActionButton: _selectedTab == 0
              ? FloatingActionButton(
                  onPressed: _showQuickTrackSheet,
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  tooltip: 'Quick track package',
                  child: const Icon(Icons.local_shipping_outlined),
                )
              : FloatingActionButton.extended(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddProduct(),
                      ),
                    );
                  },
                  backgroundColor: primaryGreen,
                  foregroundColor: Colors.white,
                  tooltip: 'List a new item',
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'List Item',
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
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bool isWide =
                          constraints.maxWidth >= 650 || isLandscape;

                      return SingleChildScrollView(
                        padding: const EdgeInsets.only(
                          top: 8,
                          right: 20,
                          bottom: 92,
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
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(right: 10),
                                        child: IconButton.filled(
                                          tooltip: 'Back',
                                          onPressed: () {
                                            if (Navigator.canPop(context)) {
                                              Navigator.pop(context);
                                            }
                                          },
                                          style: IconButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor: textDark,
                                            fixedSize: const Size(36, 36),
                                            padding: EdgeInsets.zero,
                                          ),
                                          icon: const Icon(
                                            Icons.chevron_left,
                                            size: 22,
                                          ),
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
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        IconButton.filled(
                                          tooltip: 'Your Favorites',
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const Favorites(),
                                              ),
                                            );
                                          },
                                          style: IconButton.styleFrom(
                                            backgroundColor: Colors.white,
                                            foregroundColor: textDark,
                                            fixedSize: const Size(36, 36),
                                            padding: EdgeInsets.zero,
                                            side: BorderSide(
                                              color: textMuted.withValues(
                                                alpha: 0.3,
                                              ),
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.favorite_border,
                                            size: 18,
                                          ),
                                        ),
                                        if (thriftStore
                                            .favoriteItems.isNotEmpty)
                                          Positioned(
                                            top: 0,
                                            right: 0,
                                            child: IgnorePointer(
                                              child: Container(
                                                width: 9,
                                                height: 9,
                                                decoration: const BoxDecoration(
                                                  color: Color(0xFFC86A4B),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton.filled(
                                      tooltip: 'Open menu',
                                      onPressed: () => _scaffoldKey.currentState
                                          ?.openEndDrawer(),
                                      style: IconButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: textDark,
                                        fixedSize: const Size(36, 36),
                                        padding: EdgeInsets.zero,
                                      ),
                                      icon: const Icon(Icons.menu, size: 18),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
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
                                        'Seller (${thriftStore.sellerListings.length})',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (_selectedTab == 0) ...[
                              SizedBox(
                                height: 34,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _orderStatuses.length,
                                  separatorBuilder: (context, index) =>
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
                                            : fieldBorderColor,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      onSelected: (_) {
                                        setState(
                                          () => _selectedOrderStatus = status,
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 10),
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
                                      value: 'summary',
                                      icon: Icon(Icons.short_text, size: 17),
                                      label: Text('Summary'),
                                    ),
                                    ButtonSegment<String>(
                                      value: 'detailed',
                                      icon: Icon(Icons.timeline, size: 17),
                                      label: Text('Detailed'),
                                    ),
                                  ],
                                  selected: {_trackingViewMode},
                                  onSelectionChanged: (selection) {
                                    setState(
                                      () => _trackingViewMode = selection.first,
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 14),
                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (_selectedOrderStatus == 'All' ||
                                        _selectedOrderStatus == 'In Transit')
                                      Expanded(
                                        flex: 6,
                                        child: _buildActiveOrdersList(
                                          inTransitOrders,
                                        ),
                                      ),
                                    if (_selectedOrderStatus == 'All')
                                      const SizedBox(width: 16),
                                    if (_selectedOrderStatus == 'All' ||
                                        _selectedOrderStatus == 'Delivered')
                                      Expanded(
                                        flex: 5,
                                        child: _buildOrderHistorySection(
                                          deliveredOrders,
                                        ),
                                      ),
                                  ],
                                )
                              else ...[
                                if (_selectedOrderStatus == 'All' ||
                                    _selectedOrderStatus == 'In Transit') ...[
                                  _buildActiveOrdersList(inTransitOrders),
                                  const SizedBox(height: 20),
                                ],
                                if (_selectedOrderStatus == 'All' ||
                                    _selectedOrderStatus == 'Delivered')
                                  _buildOrderHistorySection(deliveredOrders),
                              ],
                            ] else ...[
                              _buildSellerListingsSection(),
                            ],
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

  Widget _buildActiveOrdersList(List<ItemMap> activeOrders) {
    if (activeOrders.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: fieldBorderColor),
        ),
        child: const Column(
          children: [
            Icon(Icons.local_shipping_outlined, color: textMuted, size: 32),
            SizedBox(height: 8),
            Text(
              'No parcels currently in transit.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textDark,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: activeOrders.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) =>
          _buildActiveTrackingCard(activeOrders[index]),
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
                  child: Icon(
                    Icons.local_shipping,
                    color: primaryGreen,
                    size: 24,
                  ),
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
    if (thriftStore.sellerListings.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: fieldBorderColor),
        ),
        child: Column(
          children: [
            const Icon(Icons.inventory_2_outlined, color: textMuted, size: 36),
            const SizedBox(height: 8),
            const Text(
              'No active closet listings yet.',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textDark,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddProduct()),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: badgeGreenBg,
                foregroundColor: primaryGreen,
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('List New Item'),
            ),
          ],
        ),
      );
    }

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
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = thriftStore.sellerListings[index];
            final bool isActive = (item['status'] ?? 'ACTIVE') == 'ACTIVE';
            final String sizeText =
                (item['size'] != null && item['size']!.isNotEmpty)
                    ? ' • ${item['size']}'
                    : '';

            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _buildNetworkImage(
                          item['image'] ?? '',
                          width: 56,
                          height: 56,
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
                              '${item['brand']}$sizeText • ${item['condition']} • ${item['price']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: textMuted,
                              ),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isActive ? badgeGreenBg : warningBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item['status'] ?? 'ACTIVE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isActive ? badgeGreenText : warningText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(height: 1, color: fieldBorderColor),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      FilledButton.tonal(
                        onPressed: () {
                          thriftStore.toggleSellerListingStatus(item);
                          _showFeedbackSnackBar(
                            '${item['title']} is now ${item['status']}',
                            icon: item['status'] == 'ACTIVE'
                                ? Icons.play_circle_outline
                                : Icons.pause_circle_outline,
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: isActive ? warningBg : badgeGreenBg,
                          foregroundColor:
                              isActive ? warningText : primaryGreen,
                          minimumSize: const Size(0, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          isActive ? 'Pause' : 'Activate',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => _confirmRemoveListing(item),
                        style: TextButton.styleFrom(
                          foregroundColor: dangerRed,
                          minimumSize: const Size(0, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text(
                          'Remove',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActiveTrackingCard(ItemMap order) {
    final int stepsCompleted = order['stepsCompleted'] as int;
    final double progress = (stepsCompleted / 3.0).clamp(0.0, 1.0);
    final String trackingNumber = order['trackingNumber'] as String;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primaryGreen.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildNetworkImage(
                  order['image'] as String,
                  width: 60,
                  height: 60,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ORDER #${order['id']}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order['title'] as String,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order['price'] as String,
                      style: const TextStyle(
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
                child: Text(
                  order['status'] as String,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeGreenText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Delivery progress',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: textDark.withValues(alpha: 0.8),
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            borderRadius: BorderRadius.circular(4),
            backgroundColor: tabBg,
            color: primaryGreen,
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order['courier']} • $trackingNumber',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      Text(
                        order['eta'] as String,
                        style: const TextStyle(fontSize: 11, color: textMuted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Copy tracking number',
                  onPressed: () {
                    _showFeedbackSnackBar(
                      'Tracking number $trackingNumber copied!',
                      icon: Icons.copy_outlined,
                    );
                  },
                  style: IconButton.styleFrom(
                    foregroundColor: textMuted,
                    minimumSize: const Size(32, 32),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.copy_outlined, size: 17),
                ),
              ],
            ),
          ),
          if (_trackingViewMode == 'detailed') ...[
            const SizedBox(height: 16),
            _buildTimelineStep(
              title: 'Packed',
              subtitle: 'Seller packed your item',
              time: '${order['date']} • 10:24',
              isCompleted: stepsCompleted >= 1,
              isLast: false,
            ),
            _buildTimelineStep(
              title: 'Shipped',
              subtitle: 'J&T picked up the parcel',
              time: '${order['date']} • 17:40',
              isCompleted: stepsCompleted >= 2,
              isLast: false,
            ),
            _buildTimelineStep(
              title: 'Delivered',
              subtitle: order['eta'] as String,
              time: stepsCompleted >= 3 ? 'Completed' : 'Pending',
              isCompleted: stepsCompleted >= 3,
              isLast: true,
            ),
          ] else ...[
            const SizedBox(height: 10),
            Text(
              'Latest update: ${order['note']}',
              style: const TextStyle(fontSize: 12, color: textMuted),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showOrderReceiptSheet(order),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryGreen,
                    side: const BorderSide(color: primaryGreen),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text(
                    'Details',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: () => _confirmMarkDelivered(order),
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text(
                    'Received',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _showReportIssueDialog(order),
              style: TextButton.styleFrom(
                foregroundColor: warningText,
                minimumSize: const Size(0, 32),
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              icon: const Icon(Icons.report_gmailerrorred_outlined, size: 15),
              label: const Text('Report issue', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderHistorySection(List<ItemMap> deliveredOrders) {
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
        if (deliveredOrders.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: fieldBorderColor),
            ),
            child: const Column(
              children: [
                Icon(Icons.history, color: textMuted, size: 32),
                SizedBox(height: 8),
                Text(
                  'No delivered orders yet.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: textDark,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: deliveredOrders.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final order = deliveredOrders[index];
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
                      child: _buildNetworkImage(
                        order['image'] as String,
                        width: 50,
                        height: 50,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order['title'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${order['eta']} • ${order['price']}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: textMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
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
                    IconButton.filledTonal(
                      tooltip: 'View receipt',
                      onPressed: () => _showOrderReceiptSheet(order),
                      style: IconButton.styleFrom(
                        backgroundColor: badgeGreenBg,
                        foregroundColor: primaryGreen,
                        minimumSize: const Size(36, 36),
                        padding: EdgeInsets.zero,
                      ),
                      icon: const Icon(Icons.receipt_long_outlined, size: 18),
                    ),
                  ],
                ),
              );
            },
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
                color: isCompleted
                    ? primaryGreen
                    : textMuted.withValues(alpha: 0.3),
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
    final bool isSelected = _currentBottomNav == index;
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
            MaterialPageRoute(builder: (context) => const Favorites()),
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

class _QuickTrackSheet extends StatefulWidget {
  final ValueChanged<ItemMap> onOpenReceipt;

  const _QuickTrackSheet({required this.onOpenReceipt});

  @override
  State<_QuickTrackSheet> createState() => _QuickTrackSheetState();
}

class _QuickTrackSheetState extends State<_QuickTrackSheet> {
  static const Color bgColor = Color(0xFFF8F6F0);
  static const Color primaryGreen = Color(0xFF2F3E33);
  static const Color textDark = Color(0xFF1C1C1E);
  static const Color textMuted = Color(0xFF8E8E93);
  static const Color fieldBorderColor = Color(0xFFE5E2D9);
  static const Color badgeGreenBg = Color(0xFFE2EBE0);
  static const Color badgeGreenText = Color(0xFF3F6244);
  static const Color warningBg = Color(0xFFFBF0E7);
  static const Color warningText = Color(0xFFC86A4B);

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _trackingController =
      TextEditingController(text: 'JP0129847612');

  bool _isSearching = false;
  ItemMap? _foundOrder;
  String? _errorMessage;

  @override
  void dispose() {
    _trackingController.dispose();
    super.dispose();
  }

  Future<void> _searchTracking() async {
    if (!_formKey.currentState!.validate()) return;

    final String query = _trackingController.text.trim().toLowerCase();
    setState(() {
      _isSearching = true;
      _foundOrder = null;
      _errorMessage = null;
    });

    await Future.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    ItemMap? match;
    for (final order in thriftStore.orders) {
      final String tracking =
          (order['trackingNumber'] as String).toLowerCase();
      final String id = (order['id'] as String).toLowerCase();
      if (tracking == query || id == query) {
        match = order;
        break;
      }
    }

    setState(() {
      _isSearching = false;
      _foundOrder = match;
      _errorMessage = match == null
          ? 'No order found for "${_trackingController.text.trim()}". Try JP0129847612 or TM10194.'
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD5D2C9),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const Text(
                    'Quick Track Package',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Enter an order ID (e.g. TM10281) or J&T tracking number.',
                    style: TextStyle(fontSize: 12, color: textMuted),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _trackingController,
                    textInputAction: TextInputAction.search,
                    onFieldSubmitted: (_) => _searchTracking(),
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'Please enter a tracking number or order ID'
                        : null,
                    decoration: InputDecoration(
                      hintText: 'JP0129847612',
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon:
                          const Icon(Icons.search, color: primaryGreen),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: fieldBorderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: fieldBorderColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: primaryGreen,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isSearching ? null : _searchTracking,
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSearching
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Track Now',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                  if (_isSearching) ...[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(
                      minHeight: 3,
                      color: primaryGreen,
                      backgroundColor: badgeGreenBg,
                    ),
                  ],
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: warningBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: warningText,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: warningText,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_foundOrder != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: fieldBorderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'ORDER #${_foundOrder!['id']}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: textMuted,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeGreenBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  _foundOrder!['status'] as String,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: badgeGreenText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _foundOrder!['title'] as String,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_foundOrder!['courier']} • ${_foundOrder!['eta']}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: textMuted,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.tonal(
                              onPressed: () {
                                final ItemMap order = _foundOrder!;
                                Navigator.pop(context);
                                widget.onOpenReceipt(order);
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: badgeGreenBg,
                                foregroundColor: primaryGreen,
                              ),
                              child: const Text('View Receipt'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}