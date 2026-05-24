import 'dart:io';
import 'dart:ui' show PathMetric;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../widgets/flippy_bottom_nav.dart';
import '../home/home_screen.dart';

class AddListingScreen extends StatefulWidget {
  const AddListingScreen({super.key});

  @override
  State<AddListingScreen> createState() => _AddListingScreenState();
}

class _AddListingScreenState extends State<AddListingScreen> {
  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _bg = Color(0xFFF5F5F5);
  static const Color _lightGreenFill = Color(0xFFF0F7F0);
  static const Color _border = Color(0xFFE5E7EB);
  static const Color _disabledFill = Color(0xFFF3F4F6);
  static const Color _disabledText = Color(0xFFB0B0B0);

  static const List<String> _categories = <String>[
    'Electronics',
    'Furniture',
    'Fashion',
    'Books',
    'Plants',
    'Daily Essentials',
    'Free Items',
  ];

  static const List<_ListingTypeOption> _listingTypes = <_ListingTypeOption>[
    _ListingTypeOption(value: 'sell', label: 'Sell'),
    _ListingTypeOption(value: 'swap', label: 'Swap'),
    _ListingTypeOption(value: 'free', label: 'Free'),
  ];

  static const int _maxImages = 5;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();
  final List<File> _images = <File>[];

  String _listingType = 'sell';
  String _category = 'Electronics';
  bool _isPosting = false;

  bool get _priceEnabled => _listingType == 'sell';

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_images.length >= _maxImages) return;
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked == null) return;
      setState(() => _images.add(File(picked.path)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
    }
  }

  void _removeImage(int index) {
    setState(() => _images.removeAt(index));
  }

  void _onListingTypeChanged(String type) {
    setState(() {
      _listingType = type;
      if (!_priceEnabled) {
        _priceController.clear();
      }
    });
  }

  Future<void> _postListing() async {
    if (_isPosting) return;

    final String title = _titleController.text.trim();
    final String description = _descriptionController.text.trim();
    final String location = _locationController.text.trim();
    final String priceText = _priceController.text.trim();

    if (title.isEmpty || description.isEmpty || location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields.')),
      );
      return;
    }

    double price = 0;
    if (_priceEnabled) {
      if (priceText.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a price.')),
        );
        return;
      }
      final double? parsed = double.tryParse(priceText);
      if (parsed == null || parsed < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a valid price.')),
        );
        return;
      }
      price = parsed;
    }

    setState(() => _isPosting = true);
    try {
      final String? sellerId = FirebaseAuth.instance.currentUser?.uid;
      await FirebaseFirestore.instance.collection('listings').add({
        'title': title,
        'description': description,
        'price': price,
        'category': _category,
        'listingType': _listingType,
        'locationTag': location,
        'sellerId': sellerId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Listing posted successfully!'),
          backgroundColor: _darkGreen,
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to post: $e')),
      );
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _white,
        surfaceTintColor: _white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _darkGreen),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Add Listing',
          style: TextStyle(
            color: _darkGreen,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildPhotoCard(),
              const SizedBox(height: 14),
              _buildListingTypeCard(),
              const SizedBox(height: 14),
              _buildFieldCard(
                label: 'Title',
                child: TextField(
                  controller: _titleController,
                  decoration: _fieldDecoration('e.g. Vintage Film Camera'),
                  style: const TextStyle(fontSize: 14, color: _darkText),
                  textInputAction: TextInputAction.next,
                ),
              ),
              const SizedBox(height: 14),
              _buildFieldCard(
                label: 'Price',
                child: TextField(
                  controller: _priceController,
                  enabled: _priceEnabled,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _fieldDecoration(
                    'e.g. 120',
                    enabled: _priceEnabled,
                    prefixText: '\$ ',
                  ),
                  style: TextStyle(
                    fontSize: 14,
                    color: _priceEnabled ? _darkText : _disabledText,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _buildFieldCard(
                label: 'Category',
                child: DropdownButtonFormField<String>(
                  initialValue: _category,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: _darkGreen,
                  ),
                  decoration: _fieldDecoration(''),
                  style: const TextStyle(fontSize: 14, color: _darkText),
                  items: _categories
                      .map((c) => DropdownMenuItem<String>(
                            value: c,
                            child: Text(c),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _category = value);
                  },
                ),
              ),
              const SizedBox(height: 14),
              _buildFieldCard(
                label: 'Location Tag',
                child: TextField(
                  controller: _locationController,
                  decoration: _fieldDecoration(
                    'e.g. Toul Kork, TK Campus',
                    prefixIcon: const Icon(
                      Icons.location_on_outlined,
                      color: _darkGreen,
                      size: 20,
                    ),
                  ),
                  style: const TextStyle(fontSize: 14, color: _darkText),
                  textInputAction: TextInputAction.next,
                ),
              ),
              const SizedBox(height: 14),
              _buildFieldCard(
                label: 'Description',
                child: TextField(
                  controller: _descriptionController,
                  minLines: 4,
                  maxLines: 4,
                  decoration: _fieldDecoration(
                    'Describe your item in detail...',
                  ),
                  style: const TextStyle(fontSize: 14, color: _darkText),
                  textInputAction: TextInputAction.newline,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isPosting ? null : _postListing,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _darkGreen,
                    foregroundColor: _white,
                    disabledBackgroundColor: _darkGreen,
                    disabledForegroundColor: _white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isPosting
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation<Color>(_white),
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Post Listing',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const FlippyBottomNav(activeIndex: 2),
    );
  }

  Widget _buildPhotoCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 10, left: 2),
            child: Text(
              'Photos',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
          ),
          if (_images.isEmpty)
            GestureDetector(
              onTap: _pickImage,
              behavior: HitTestBehavior.opaque,
              child: CustomPaint(
                painter: const _DashedBorderPainter(
                  color: _darkGreen,
                  radius: 14,
                  dashWidth: 6,
                  dashSpace: 4,
                  strokeWidth: 1.4,
                ),
                child: Container(
                  height: 170,
                  decoration: BoxDecoration(
                    color: _lightGreenFill,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.camera_alt_outlined,
                        color: _darkGreen,
                        size: 34,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Tap to add photos',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _darkGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add up to $_maxImages photos',
                        style: const TextStyle(
                          fontSize: 12,
                          color: _gray,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 12,
              children: [
                for (int i = 0; i < _images.length; i++)
                  _ImageThumb(
                    file: _images[i],
                    onRemove: () => _removeImage(i),
                  ),
                if (_images.length < _maxImages)
                  GestureDetector(
                    onTap: _pickImage,
                    behavior: HitTestBehavior.opaque,
                    child: CustomPaint(
                      painter: const _DashedBorderPainter(
                        color: _darkGreen,
                        radius: 12,
                        dashWidth: 5,
                        dashSpace: 4,
                        strokeWidth: 1.4,
                      ),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: _lightGreenFill,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.add_a_photo_outlined,
                          color: _darkGreen,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildListingTypeCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 10, left: 2),
            child: Text(
              'Listing Type',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
          ),
          Row(
            children: [
              for (int i = 0; i < _listingTypes.length; i++) ...[
                Expanded(
                  child: _TypePill(
                    label: _listingTypes[i].label,
                    active: _listingType == _listingTypes[i].value,
                    onTap: () => _onListingTypeChanged(_listingTypes[i].value),
                  ),
                ),
                if (i != _listingTypes.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFieldCard({required String label, required Widget child}) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 2),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _fieldDecoration(
    String hint, {
    Widget? prefixIcon,
    String? prefixText,
    bool enabled = true,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 14),
      isDense: true,
      filled: true,
      fillColor: enabled ? _white : _disabledFill,
      prefixIcon: prefixIcon,
      prefixText: prefixText,
      prefixStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: enabled ? _darkText : _disabledText,
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _darkGreen, width: 1.5),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
    );
  }
}

class _ListingTypeOption {
  const _ListingTypeOption({required this.value, required this.label});
  final String value;
  final String label;
}

class _TypePill extends StatelessWidget {
  const _TypePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _border = Color(0xFFE0E0E0);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: active ? _darkGreen : _white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? _darkGreen : _border),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: active ? _white : _darkText,
          ),
        ),
      ),
    );
  }
}

class _ImageThumb extends StatelessWidget {
  const _ImageThumb({required this.file, required this.onRemove});

  final File file;
  final VoidCallback onRemove;

  static const Color _red = Color(0xFFE53935);
  static const Color _white = Color(0xFFFFFFFF);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 86,
      height: 86,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4, right: 4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                file,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: GestureDetector(
              onTap: onRemove,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: _red,
                  shape: BoxShape.circle,
                  border: Border.all(color: _white, width: 1.5),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.close,
                  size: 12,
                  color: _white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.dashWidth,
    required this.dashSpace,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double dashWidth;
  final double dashSpace;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final Path path = Path()..addRRect(rrect);

    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return color != oldDelegate.color ||
        radius != oldDelegate.radius ||
        dashWidth != oldDelegate.dashWidth ||
        dashSpace != oldDelegate.dashSpace ||
        strokeWidth != oldDelegate.strokeWidth;
  }
}
