import 'dart:ui';
import 'package:flutter/material.dart';
import 'favorites.dart';
import 'order_history_tracking.dart';

class AddProduct extends StatefulWidget {
  const AddProduct({super.key});

  @override
  State<AddProduct> createState() => _AddProductState();
}

class _AddProductState extends State<AddProduct> {
  static const Color bgColor = Color(0xFFF8F6F0);
  static const Color primaryGreen = Color(0xFF2F3E33);
  static const Color addPhotoBg = Color(0xFFE2EBE0);
  static const Color addPhotoBorder = Color(0xFFB8C8B5);
  static const Color warningBg = Color(0xFFFBF0E7);
  static const Color warningText = Color(0xFFC86A4B);
  static const Color fieldBorderColor = Color(0xFFE5E2D9);
  static const Color textDark = Color(0xFF1C1C1E);
  static const Color textMuted = Color(0xFF8E8E93);
  static const Color dangerRed = Color(0xFFC84B4B);

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final _titleController =
      TextEditingController(text: 'Olive Linen Work Jacket');
  final _brandController = TextEditingController(text: 'MUJI');
  String? _selectedCategory = 'Outerwear';
  final _priceController = TextEditingController(text: '185.000');
  final _descController = TextEditingController(
    text:
        'Tiny thread pull near left cuff; light fading at elbows. No stains, odors, or missing buttons.',
  );

  String _selectedCondition = '90%';
  final List<String> _conditions = ['70%', '80%', '90%', 'Like New'];
  bool _isNegotiable = true;
  bool _isHonestFlawChecked = true;

  String _selectedSize = 'M';
  final List<String> _sizes = ['S', 'M', 'L', 'XL'];

  bool _isPublishing = false;

  final List<String> _photos = [
    'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=500',
    'https://images.unsplash.com/photo-1544441893-675973e31985?w=500',
    'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=500',
  ];

  void _showFeedbackSnackBar(
    String message, {
    SnackBarAction? action,
    IconData icon = Icons.info_outline,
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

  void _addSamplePhoto() {
    if (_photos.length >= 6) {
      _showFeedbackSnackBar(
        'Maximum 6 photos reached.',
        icon: Icons.warning_amber_rounded,
      );
      return;
    }

    const String newUrl =
        'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=500';
    setState(() => _photos.add(newUrl));

    _showFeedbackSnackBar(
      'Photo added (${_photos.length}/6)',
      icon: Icons.add_photo_alternate_outlined,
      action: SnackBarAction(
        label: 'UNDO',
        textColor: const Color(0xFFB8E2BA),
        onPressed: () {
          if (_photos.isNotEmpty) {
            setState(() => _photos.removeLast());
          }
        },
      ),
    );
  }

  void _removePhotoAt(int index) {
    final String removedUrl = _photos[index];
    setState(() => _photos.removeAt(index));

    _showFeedbackSnackBar(
      'Photo removed',
      icon: Icons.delete_outline,
      action: SnackBarAction(
        label: 'UNDO',
        textColor: const Color(0xFFB8E2BA),
        onPressed: () {
          final int safeIndex = index.clamp(0, _photos.length);
          setState(() => _photos.insert(safeIndex, removedUrl));
        },
      ),
    );
  }

  Future<void> _confirmResetForm() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Reset listing form?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'All entered title, brand, price, and description notes will be cleared.',
          style: TextStyle(fontSize: 14, color: textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel', style: TextStyle(color: textMuted)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: dangerRed),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    _formKey.currentState?.reset();
    setState(() {
      _titleController.clear();
      _brandController.clear();
      _priceController.clear();
      _descController.clear();
      _selectedCategory = 'Outerwear';
      _selectedCondition = '90%';
      _selectedSize = 'M';
      _isNegotiable = true;
      _isHonestFlawChecked = false;
    });
    _showFeedbackSnackBar('Form cleared', icon: Icons.refresh);
  }

  void _showPreviewSheet() {
    if (!_formKey.currentState!.validate()) {
      _showFeedbackSnackBar(
        'Please complete required fields before previewing.',
        icon: Icons.warning_amber_rounded,
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
              const Text(
                'Buyer Preview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: fieldBorderColor),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        _photos.first,
                        width: 90,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 90,
                          height: 100,
                          color: const Color(0xFFEEECE5),
                          child: const Icon(
                            Icons.image_not_supported_outlined,
                            color: textMuted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_brandController.text.trim().toUpperCase()} • $_selectedSize',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: textMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _titleController.text.trim(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_selectedCategory ?? 'Outerwear'} • $_selectedCondition Good',
                            style: const TextStyle(
                              fontSize: 12,
                              color: textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Rp ${_priceController.text.trim()}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: primaryGreen,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _isNegotiable ? 'Open to Offers' : 'Fixed Price',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: warningText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _descController.text.trim(),
                style: const TextStyle(fontSize: 12, color: textMuted),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryGreen,
                        side: const BorderSide(color: primaryGreen),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Keep Editing'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _publishListing();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Publish Now'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _publishListing() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_isHonestFlawChecked) {
      _showFeedbackSnackBar(
        'Please confirm honest flaw notes before publishing.',
        icon: Icons.warning_amber_rounded,
        action: SnackBarAction(
          label: 'CHECK',
          textColor: const Color(0xFFB8E2BA),
          onPressed: () => setState(() => _isHonestFlawChecked = true),
        ),
      );
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Publish this listing?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: Text(
          '${_titleController.text.trim()} (Size $_selectedSize, $_selectedCondition) will go live for Rp ${_priceController.text.trim()}.',
          style: const TextStyle(fontSize: 14, color: textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel', style: TextStyle(color: textMuted)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: primaryGreen),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm Publish'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isPublishing = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    thriftStore.addSellerListing({
      'title': _titleController.text.trim(),
      'brand': _brandController.text.trim(),
      'category': _selectedCategory ?? 'Outerwear',
      'size': _selectedSize,
      'price': 'Rp ${_priceController.text.trim()}',
      'condition': _selectedCondition,
      'status': 'ACTIVE',
      'negotiable': _isNegotiable ? 'Open to Offers' : 'Fixed Price',
      'image': _photos.first,
    });

    setState(() => _isPublishing = false);

    _showFeedbackSnackBar(
      'Listing published successfully!',
      icon: Icons.check_circle_outline,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const OrderHistoryAndTracking(),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: bgColor,
      endDrawer: _buildDrawer(context),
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
                    'List an Item',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Open seller menu',
                    onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: textDark,
                      fixedSize: const Size(38, 38),
                      padding: EdgeInsets.zero,
                    ),
                    icon: const Icon(Icons.more_horiz, size: 22),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double horizontalPad =
                      constraints.maxWidth > 700 ? screenWidth * 0.12 : 20.0;

                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPad,
                      vertical: 10,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Photos',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: textDark,
                                ),
                              ),
                              Text(
                                '${_photos.length} / 6 uploaded',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 120,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _photos.length + 1,
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  return GestureDetector(
                                    onTap: _addSamplePhoto,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: CustomPaint(
                                        painter: _DashedBorderPainter(
                                          color: addPhotoBorder,
                                          strokeWidth: 1.5,
                                          radius: 16,
                                        ),
                                        child: Container(
                                          width: 95,
                                          height: 120,
                                          decoration: BoxDecoration(
                                            color: addPhotoBg,
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                          child: const Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.camera_alt_outlined,
                                                color: primaryGreen,
                                                size: 26,
                                              ),
                                              SizedBox(height: 6),
                                              Text(
                                                'Add Photo',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: primaryGreen,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                final int photoIdx = index - 1;
                                final String url = _photos[photoIdx];
                                return Container(
                                  width: 95,
                                  height: 120,
                                  margin: const EdgeInsets.only(right: 12),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.network(
                                          url,
                                          fit: BoxFit.cover,
                                          loadingBuilder: (
                                            context,
                                            child,
                                            loadingProgress,
                                          ) {
                                            if (loadingProgress == null) {
                                              return child;
                                            }
                                            return Container(
                                              color: const Color(0xFFEEECE5),
                                              alignment: Alignment.center,
                                              child: const SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: primaryGreen,
                                                ),
                                              ),
                                            );
                                          },
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) =>
                                              Container(
                                            color: const Color(0xFFEEECE5),
                                            alignment: Alignment.center,
                                            child: const Icon(
                                              Icons
                                                  .image_not_supported_outlined,
                                              color: textMuted,
                                            ),
                                          ),
                                        ),
                                        if (photoIdx == 0)
                                          Positioned(
                                            bottom: 8,
                                            left: 8,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: primaryGreen.withValues(
                                                  alpha: 0.85,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: const Text(
                                                'COVER',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                        if (_photos.length > 1)
                                          Positioned(
                                            top: 4,
                                            right: 4,
                                            child: IconButton(
                                              tooltip: 'Remove photo',
                                              onPressed: () =>
                                                  _removePhotoAt(photoIdx),
                                              style: IconButton.styleFrom(
                                                backgroundColor: Colors.black
                                                    .withValues(alpha: 0.55),
                                                foregroundColor: Colors.white,
                                                minimumSize: const Size(24, 24),
                                                fixedSize: const Size(24, 24),
                                                padding: EdgeInsets.zero,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                              ),
                                              icon: const Icon(
                                                Icons.close,
                                                size: 13,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Show front, back, label, and every flaw in bright natural light.',
                            style: TextStyle(fontSize: 12, color: textMuted),
                          ),
                          const SizedBox(height: 20),
                          _buildLabel('Title'),
                          _buildFormField(
                            controller: _titleController,
                            validator: (val) =>
                                (val == null || val.trim().isEmpty)
                                    ? 'Title is required'
                                    : null,
                          ),
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('Brand'),
                                    _buildFormField(
                                      controller: _brandController,
                                      validator: (val) =>
                                          (val == null || val.trim().isEmpty)
                                              ? 'Required'
                                              : null,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('Category'),
                                    DropdownButtonFormField<String>(
                                      key: ValueKey(_selectedCategory),
                                      initialValue: _selectedCategory,
                                      isExpanded: true,
                                      icon: const Icon(
                                        Icons.keyboard_arrow_down,
                                        color: textMuted,
                                      ),
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: Colors.white,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                            color: fieldBorderColor,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: const BorderSide(
                                            color: fieldBorderColor,
                                          ),
                                        ),
                                      ),
                                      items: [
                                        'Outerwear',
                                        'Shirts',
                                        'Pants',
                                        'Shoes'
                                      ]
                                          .map(
                                            (cat) => DropdownMenuItem(
                                              value: cat,
                                              child: Text(
                                                cat,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: textDark,
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (val) => setState(
                                        () => _selectedCategory = val,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildLabel('Size'),
                              Text(
                                'Selected: $_selectedSize',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: primaryGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<String>(
                              showSelectedIcon: false,
                              style: SegmentedButton.styleFrom(
                                selectedBackgroundColor: primaryGreen,
                                selectedForegroundColor: Colors.white,
                                backgroundColor: Colors.white,
                                foregroundColor: textDark,
                                side: const BorderSide(color: fieldBorderColor),
                                visualDensity: VisualDensity.compact,
                              ),
                              segments: _sizes
                                  .map(
                                    (size) => ButtonSegment<String>(
                                      value: size,
                                      label: Text(
                                        size,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              selected: {_selectedSize},
                              onSelectionChanged: (selection) {
                                setState(
                                  () => _selectedSize = selection.first,
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('Price'),
                          _buildFormField(
                            controller: _priceController,
                            suffixText: 'IDR',
                            keyboardType: TextInputType.number,
                            validator: (val) =>
                                (val == null || val.trim().isEmpty)
                                    ? 'Price is required'
                                    : null,
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildLabel('Item Condition'),
                              Text(
                                '$_selectedCondition Good',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: primaryGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: _conditions.asMap().entries.map((entry) {
                              int idx = entry.key;
                              String cond = entry.value;
                              bool isSelected = _selectedCondition == cond;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: idx == _conditions.length - 1
                                        ? 0
                                        : 8,
                                  ),
                                  child: ChoiceChip(
                                    label: SizedBox(
                                      width: double.infinity,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          cond,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: isSelected
                                                ? Colors.white
                                                : textDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                    selected: isSelected,
                                    showCheckmark: false,
                                    selectedColor: primaryGreen,
                                    backgroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 4,
                                    ),
                                    side: BorderSide(
                                      color: isSelected
                                          ? primaryGreen
                                          : fieldBorderColor,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    onSelected: (_) => setState(
                                      () => _selectedCondition = cond,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: warningBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  color: warningText,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Add honest flaws/minus notes to build buyer trust.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: warningText,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('Description & Flaws'),
                          _buildFormField(
                            controller: _descController,
                            maxLines: 3,
                            validator: (val) =>
                                (val == null || val.trim().isEmpty)
                                    ? 'Please describe item condition'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: fieldBorderColor),
                            ),
                            child: Column(
                              children: [
                                SwitchListTile(
                                  dense: true,
                                  title: const Text(
                                    'Open to Offers (Negotiable)',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: textDark,
                                    ),
                                  ),
                                  subtitle: const Text(
                                    'Allow buyers to send price offers',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: textMuted,
                                    ),
                                  ),
                                  value: _isNegotiable,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: primaryGreen,
                                  onChanged: (val) => setState(
                                    () => _isNegotiable = val,
                                  ),
                                ),
                                const Divider(
                                  height: 1,
                                  color: fieldBorderColor,
                                ),
                                CheckboxListTile(
                                  dense: true,
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  activeColor: primaryGreen,
                                  title: const Text(
                                    'I confirm all flaws are accurately listed',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: textDark,
                                    ),
                                  ),
                                  value: _isHonestFlawChecked,
                                  onChanged: (val) => setState(
                                    () => _isHonestFlawChecked = val ?? false,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed:
                                  _isPublishing ? null : _confirmResetForm,
                              style: TextButton.styleFrom(
                                foregroundColor: dangerRed,
                              ),
                              icon: const Icon(Icons.restart_alt, size: 17),
                              label: const Text('Reset form'),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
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
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Color(0xFFDDDCD5), width: 1.0),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isPublishing)
                const LinearProgressIndicator(
                  minHeight: 3,
                  color: primaryGreen,
                  backgroundColor: addPhotoBg,
                ),
              Padding(
                padding: EdgeInsets.only(
                  top: isLandscape ? 8 : 12,
                  right: 20,
                  bottom: isLandscape ? 8 : 14,
                  left: 20,
                ),
                child: Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _isPublishing ? null : _showPreviewSheet,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryGreen,
                        side: const BorderSide(color: primaryGreen),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: const Text(
                        'Preview',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _isPublishing ? null : _publishListing,
                        style: FilledButton.styleFrom(
                          backgroundColor: primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isPublishing
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Publishing...',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Publish Listing',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.auto_awesome, size: 18),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
                  child: Icon(Icons.storefront, color: primaryGreen, size: 24),
                ),
                SizedBox(height: 10),
                Text(
                  'ThriftMate Seller',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Quick Navigation Menu',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add_circle, color: primaryGreen),
            title: const Text('List an Item (Sell)'),
            onTap: () => Navigator.pop(context),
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
            leading: const Icon(Icons.favorite_border, color: textDark),
            title: const Text('Your Favorites'),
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

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: textDark,
        ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    String? suffixText,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 14, color: textDark),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        suffixIcon: suffixText != null
            ? Padding(
                padding: const EdgeInsets.only(right: 14, top: 12),
                child: Text(
                  suffixText,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textMuted,
                  ),
                ),
              )
            : null,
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
          borderSide: const BorderSide(color: primaryGreen, width: 1.5),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;

  _DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.radius = 16.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    final Path path = Path()..addRRect(rrect);
    final Path dashPath = Path();

    double distance = 0.0;
    for (final PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        dashPath.addPath(
          pathMetric.extractPath(distance, distance + 6),
          Offset.zero,
        );
        distance += 10;
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}