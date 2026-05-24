import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/listing_model.dart';
import '../../widgets/flippy_bottom_nav.dart';
import 'edit_listing_screen.dart';
import 'product_detail_screen.dart';

class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({super.key});

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen> {
  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _lightGreen = Color(0xFFF0F7F0);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _lightGray = Color(0xFFF5F5F5);
  static const Color _darkText = Color(0xFF1B2B22);

  static const List<String> _filters = <String>['All', 'Active', 'Sold', 'Free'];

  String _selectedFilter = 'All';

  final List<_MyListing> _listings = <_MyListing>[
    _MyListing(
      id: 'm1',
      title: 'Vintage Film Camera',
      price: 120,
      locationTag: 'Downtown, 1.2mi',
      imageUrl: 'https://picsum.photos/seed/camera/200/200',
      listingType: 'sell',
      status: 'active',
    ),
    _MyListing(
      id: 'm2',
      title: 'Designer Lounge Chair',
      price: 0,
      locationTag: 'Westside, 3.4mi',
      imageUrl: 'https://picsum.photos/seed/chair/200/200',
      listingType: 'swap',
      status: 'active',
    ),
    _MyListing(
      id: 'm3',
      title: 'Minimalist Desk Lamp',
      price: 45,
      locationTag: 'North Hills, 5.0mi',
      imageUrl: 'https://picsum.photos/seed/lamp/200/200',
      listingType: 'sell',
      status: 'active',
    ),
    _MyListing(
      id: 'm4',
      title: 'Vintage Keyboard',
      price: 85,
      locationTag: 'Toul Kork, 2.1mi',
      imageUrl: 'https://picsum.photos/seed/keyboard/200/200',
      listingType: 'sell',
      status: 'active',
    ),
    _MyListing(
      id: 'm5',
      title: 'Linen Sofa',
      price: 220,
      locationTag: 'BKK1, 1.5mi',
      imageUrl: 'https://picsum.photos/seed/sofa/200/200',
      listingType: 'sell',
      status: 'sold',
    ),
    _MyListing(
      id: 'm6',
      title: 'Succulent Trio',
      price: 0,
      locationTag: 'East End, 0.8mi',
      imageUrl: 'https://picsum.photos/seed/succulent/200/200',
      listingType: 'free',
      status: 'active',
    ),
    _MyListing(
      id: 'm7',
      title: 'Moving Boxes (x10)',
      price: 0,
      locationTag: 'Riverside, 2.7mi',
      imageUrl: 'https://picsum.photos/seed/boxes/200/200',
      listingType: 'free',
      status: 'active',
    ),
  ];

  int get _activeCount => _listings
      .where((l) => l.status == 'active' && l.listingType != 'free')
      .length;
  int get _soldCount =>
      _listings.where((l) => l.status == 'sold').length;
  int get _freeCount =>
      _listings.where((l) => l.listingType == 'free').length;

  List<_MyListing> get _filtered {
    switch (_selectedFilter) {
      case 'Active':
        return _listings
            .where((l) => l.status == 'active' && l.listingType != 'free')
            .toList();
      case 'Sold':
        return _listings.where((l) => l.status == 'sold').toList();
      case 'Free':
        return _listings.where((l) => l.listingType == 'free').toList();
      case 'All':
      default:
        return _listings;
    }
  }

  void _onFilterTap(String filter) {
    setState(() => _selectedFilter = filter);
  }

  void _onEdit(_MyListing listing) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditListingScreen(
          listing: _toListingModel(listing),
        ),
      ),
    );
  }

  ListingModel _toListingModel(_MyListing l) {
    return ListingModel(
      id: l.id,
      title: l.title,
      description: 'No description provided yet.',
      price: l.price,
      category: 'Item',
      listingType: l.listingType,
      locationTag: l.locationTag,
      imageUrl: l.imageUrl,
      sellerId: FirebaseAuth.instance.currentUser?.uid ?? '',
      createdAt: DateTime.now(),
    );
  }

  void _openListing(_MyListing listing) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          listing: _toListingModel(listing),
        ),
      ),
    );
  }

  Future<void> _onDelete(_MyListing listing) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete listing?'),
        content: Text('"${listing.title}" will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      debugPrint('Delete: ${listing.title}');
      setState(() => _listings.removeWhere((l) => l.id == listing.id));
    }
  }

  void _onPostFirstListing() {
    debugPrint('Post your first listing tapped');
  }

  @override
  Widget build(BuildContext context) {
    final List<_MyListing> filtered = _filtered;

    return Scaffold(
      backgroundColor: _lightGray,
      appBar: AppBar(
        backgroundColor: _white,
        surfaceTintColor: _white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          'My Listings',
          style: TextStyle(
            color: _darkGreen,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(child: _statChip('$_activeCount Active')),
                  const SizedBox(width: 10),
                  Expanded(child: _statChip('$_soldCount Sold')),
                  const SizedBox(width: 10),
                  Expanded(child: _statChip('$_freeCount Free')),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final String label = _filters[index];
                  final bool active = label == _selectedFilter;
                  return _FilterPill(
                    label: label,
                    active: active,
                    onTap: () => _onFilterTap(label),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: filtered.isEmpty
                  ? _emptyState()
                  : ListView.separated(
                      padding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final _MyListing listing = filtered[index];
                        return _ListingRow(
                          listing: listing,
                          onTap: () => _openListing(listing),
                          onEdit: () => _onEdit(listing),
                          onDelete: () => _onDelete(listing),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const FlippyBottomNav(activeIndex: 1),
    );
  }

  Widget _statChip(String label) {
    return Container(
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _lightGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: _darkGreen,
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: _darkGreen,
            ),
            const SizedBox(height: 16),
            const Text(
              'No listings yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tap + to post your first listing',
              style: TextStyle(fontSize: 13, color: _gray),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: _onPostFirstListing,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _darkGreen,
                  foregroundColor: _white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Post Your First Listing',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

class _MyListing {
  _MyListing({
    required this.id,
    required this.title,
    required this.price,
    required this.locationTag,
    required this.imageUrl,
    required this.listingType,
    required this.status,
  });

  final String id;
  final String title;
  final double price;
  final String locationTag;
  final String imageUrl;
  final String listingType;
  final String status;
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _darkGray = Color(0xFF555555);
  static const Color _border = Color(0xFFE0E0E0);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
            color: active ? _white : _darkGray,
          ),
        ),
      ),
    );
  }
}

class _ListingRow extends StatelessWidget {
  const _ListingRow({
    required this.listing,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final _MyListing listing;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _border = Color(0xFFEFEFEF);
  static const Color _swapOrange = Color(0xFFE07A1F);
  static const Color _freeBlue = Color(0xFF2563EB);
  static const Color _soldGray = Color(0xFF8A8A8A);

  ({Color color, String text}) _badge() {
    if (listing.status == 'sold') {
      return (color: _soldGray, text: 'SOLD');
    }
    switch (listing.listingType) {
      case 'swap':
        return (color: _swapOrange, text: 'SWAP');
      case 'free':
        return (color: _freeBlue, text: 'FREE');
      case 'sell':
      default:
        return (color: _darkGreen, text: 'SELL');
    }
  }

  String _priceLabel() {
    if (listing.listingType == 'swap') return 'Trade';
    if (listing.listingType == 'free') return 'Free';
    return '\$${listing.price.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final badge = _badge();

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: _white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 80,
                height: 80,
                child: CachedNetworkImage(
                  imageUrl: listing.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) =>
                      Container(color: const Color(0xFFF3F4F6)),
                  errorWidget: (_, __, ___) => Container(
                    color: const Color(0xFFF3F4F6),
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: _gray,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    listing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _darkText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _priceLabel(),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: _darkGreen,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: _darkGreen,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          listing.locationTag,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _gray,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badge.color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge.text,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: _white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: _gray, size: 20),
              padding: EdgeInsets.zero,
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (ctx) => const [
                PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18, color: _darkText),
                      SizedBox(width: 10),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, size: 18, color: Colors.red),
                      SizedBox(width: 10),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
