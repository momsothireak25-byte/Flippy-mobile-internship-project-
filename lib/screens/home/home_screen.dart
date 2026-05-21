import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../models/listing_model.dart';
import '../../services/auth_service.dart';
import '../../widgets/flippy_bottom_nav.dart';
import '../auth/login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _lightGray = Color(0xFFF3F4F6);
  static const Color _darkText = Color(0xFF1B2B22);

  static const List<String> _categories = <String>[
    'Electronics',
    'Furniture',
    'Vintage',
    'Plants',
    'Books',
    'Clothes',
    'Free Items',
  ];

  static final List<ListingModel> _listings = <ListingModel>[
    ListingModel(
      id: '1',
      title: 'Vintage Film Camera',
      description: 'Working 35mm film camera, lightly used.',
      price: 120,
      category: 'Electronics',
      listingType: 'sell',
      locationTag: 'Downtown, 1.2mi',
      imageUrl: 'https://picsum.photos/seed/camera/400/400',
      sellerId: 'u1',
      createdAt: DateTime(2024, 6, 1),
    ),
    ListingModel(
      id: '2',
      title: 'Designer Lounge Chair',
      description: 'Mid-century lounge chair, great condition.',
      price: 0,
      category: 'Furniture',
      listingType: 'swap',
      locationTag: 'Westside, 3.4mi',
      imageUrl: 'https://picsum.photos/seed/chair/400/400',
      sellerId: 'u2',
      createdAt: DateTime(2024, 6, 2),
    ),
    ListingModel(
      id: '3',
      title: 'Minimalist Desk Lamp',
      description: 'Matte black adjustable desk lamp.',
      price: 45,
      category: 'Furniture',
      listingType: 'sell',
      locationTag: 'North Hills, 5.0mi',
      imageUrl: 'https://picsum.photos/seed/lamp/400/400',
      sellerId: 'u3',
      createdAt: DateTime(2024, 6, 3),
    ),
    ListingModel(
      id: '4',
      title: 'Succulent Trio',
      description: 'Three small succulents in ceramic pots.',
      price: 0,
      category: 'Plants',
      listingType: 'free',
      locationTag: 'East End, 0.8mi',
      imageUrl: 'https://picsum.photos/seed/succulent/400/400',
      sellerId: 'u4',
      createdAt: DateTime(2024, 6, 4),
    ),
    ListingModel(
      id: '5',
      title: 'Vintage Keyboard',
      description: 'Mechanical keyboard, retro keycaps.',
      price: 85,
      category: 'Electronics',
      listingType: 'sell',
      locationTag: 'Toul Kork, 2.1mi',
      imageUrl: 'https://picsum.photos/seed/keyboard/400/400',
      sellerId: 'u5',
      createdAt: DateTime(2024, 6, 5),
    ),
    ListingModel(
      id: '6',
      title: 'Art Books Bundle',
      description: 'Stack of contemporary art and design books.',
      price: 0,
      category: 'Books',
      listingType: 'swap',
      locationTag: 'BKK1, 1.5mi',
      imageUrl: 'https://picsum.photos/seed/books/400/400',
      sellerId: 'u6',
      createdAt: DateTime(2024, 6, 6),
    ),
  ];

  String _selectedCategory = 'Electronics';

  List<ListingModel> get _filteredListings {
    if (_selectedCategory == 'Free Items') {
      return _listings.where((l) => l.listingType == 'free').toList();
    }
    return _listings.where((l) => l.category == _selectedCategory).toList();
  }

  void _onCategoryTap(String category) {
    setState(() => _selectedCategory = category);
  }

  void _onListingTap(ListingModel listing) {
    debugPrint('Opening listing: ${listing.title}');
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _white,
      appBar: AppBar(
        backgroundColor: _white,
        surfaceTintColor: _white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: const Padding(
          padding: EdgeInsets.only(left: 16),
          child: Icon(Icons.ac_unit, color: _darkGreen, size: 24),
        ),
        title: const Text(
          'Flippy',
          style: TextStyle(
            color: _darkGreen,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: _darkText),
            onPressed: () => debugPrint('Notifications tapped'),
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout, color: _darkText),
            onPressed: _logout,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: _buildSearchBar(),
            ),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final String category = _categories[index];
                  final bool active = category == _selectedCategory;
                  return _CategoryChip(
                    label: category,
                    active: active,
                    onTap: () => _onCategoryTap(category),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: const [
                  Text(
                    'Fresh Finds Near You',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: _darkText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _filteredListings.isEmpty
                  ? const Center(
                      child: Text(
                        'No listings in this category yet.',
                        style: TextStyle(color: _gray, fontSize: 13),
                      ),
                    )
                  : GridView.builder(
                      padding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.6,
                      ),
                      itemCount: _filteredListings.length,
                      itemBuilder: (context, index) {
                        final ListingModel listing = _filteredListings[index];
                        return _ListingCard(
                          listing: listing,
                          onTap: () => _onListingTap(listing),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const FlippyBottomNav(activeIndex: 0),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: _lightGray,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Icon(Icons.search, color: _gray, size: 20),
          const SizedBox(width: 8),
          const Expanded(
            child: TextField(
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search for vintage, tech, furniture...',
                hintStyle: TextStyle(color: _gray, fontSize: 13),
              ),
              style: TextStyle(fontSize: 13, color: _darkText),
            ),
          ),
          GestureDetector(
            onTap: () => debugPrint('Filter tapped'),
            behavior: HitTestBehavior.opaque,
            child: const Icon(Icons.tune, color: _gray, size: 20),
          ),
        ],
      ),
    );
  }

}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? _darkGreen : _white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? _darkGreen : _border,
          ),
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

class _ListingCard extends StatelessWidget {
  const _ListingCard({
    required this.listing,
    required this.onTap,
  });

  final ListingModel listing;
  final VoidCallback onTap;

  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _border = Color(0xFFEFEFEF);
  static const Color _swapOrange = Color(0xFFE07A1F);
  static const Color _freeBlue = Color(0xFF2563EB);

  Color _badgeColor() {
    switch (listing.listingType) {
      case 'swap':
        return _swapOrange;
      case 'free':
        return _freeBlue;
      case 'sell':
      default:
        return _darkGreen;
    }
  }

  String _badgeLabel() {
    switch (listing.listingType) {
      case 'swap':
        return 'SWAP';
      case 'free':
        return 'FREE';
      case 'sell':
      default:
        return 'SELL';
    }
  }

  String _priceLabel() {
    if (listing.listingType == 'swap') return 'Trade';
    if (listing.listingType == 'free') return 'Free';
    return '\$${listing.price.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: listing.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: const Color(0xFFF3F4F6),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: const Color(0xFFF3F4F6),
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          color: _gray,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _badgeColor(),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _badgeLabel(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: _white,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: GestureDetector(
                        onTap: () =>
                            debugPrint('Save tapped: ${listing.title}'),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            color: _white,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.favorite_border,
                            size: 16,
                            color: _darkText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      listing.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _darkText,
                      ),
                    ),
                    Text(
                      _priceLabel(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: _darkText,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: _gray,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            listing.locationTag,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: _gray,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
