import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/listing_model.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';
import '../../services/favorites_service.dart';
import '../../widgets/flippy_bottom_nav.dart';
import '../auth/login_screen.dart';
import '../listings/product_detail_screen.dart';
import '../messages/messages_screen.dart';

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
    'All',
    'Electronics',
    'Furniture',
    'Vintage',
    'Plants',
    'Books',
    'Clothes',
    'Free Items',
  ];

  List<ListingModel> _listings = <ListingModel>[];
  bool _isLoading = true;

  String _selectedCategory = 'All';

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();

  String _searchQuery = '';
  String _listingTypeFilter = 'all';
  double? _minPrice;
  double? _maxPrice;
  String _sortBy = 'newest';

  @override
  void initState() {
    super.initState();
    _loadListings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  Future<void> _loadListings() async {
    try {
      setState(() => _isLoading = true);
      final QuerySnapshot<Map<String, dynamic>> snap =
          await FirebaseFirestore.instance
              .collection('listings')
              .where('isActive', isEqualTo: true)
              .orderBy('createdAt', descending: true)
              .get();

      final List<ListingModel> listings = snap.docs.map((doc) {
        final Map<String, dynamic> data = doc.data();
        return ListingModel(
          id: doc.id,
          title: (data['title'] as String?) ?? '',
          description: (data['description'] as String?) ?? '',
          price: (data['price'] ?? 0).toDouble(),
          category: (data['category'] as String?) ?? '',
          listingType: (data['listingType'] as String?) ?? 'sell',
          locationTag: (data['locationTag'] as String?) ?? '',
          imageUrl: (data['imageUrl'] as String?) ?? '',
          sellerId: (data['sellerId'] as String?) ?? '',
          createdAt:
              (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();

      if (!mounted) return;
      setState(() {
        _listings = listings;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading listings: $e')),
      );
    }
  }

  List<ListingModel> get _filteredListings {
    Iterable<ListingModel> result = _listings;

    if (_selectedCategory != 'All') {
      if (_selectedCategory == 'Free Items') {
        result =
            result.where((l) => l.listingType.toLowerCase() == 'free');
      } else {
        result = result.where((l) => l.category == _selectedCategory);
      }
    }

    if (_listingTypeFilter != 'all') {
      result = result.where((l) => l.listingType == _listingTypeFilter);
    }

    if (_listingTypeFilter == 'sell') {
      if (_minPrice != null) {
        result = result.where((l) => l.price >= _minPrice!);
      }
      if (_maxPrice != null) {
        result = result.where((l) => l.price <= _maxPrice!);
      }
    }

    if (_searchQuery.isNotEmpty) {
      final String q = _searchQuery.toLowerCase();
      result = result.where((l) =>
          l.title.toLowerCase().contains(q) ||
          l.description.toLowerCase().contains(q));
    }

    final List<ListingModel> sorted = result.toList();
    switch (_sortBy) {
      case 'lowest':
        sorted.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'highest':
        sorted.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'newest':
      default:
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return sorted;
  }

  void _onCategoryTap(String category) {
    setState(() => _selectedCategory = category);
  }

  void _applyFilters(String type, String sort) {
    setState(() {
      _listingTypeFilter = type;
      _sortBy = sort;
      _minPrice = double.tryParse(_minPriceController.text.trim());
      _maxPrice = double.tryParse(_maxPriceController.text.trim());
    });
  }

  void _openFilterSheet() {
    String type = _listingTypeFilter;
    String sort = _sortBy;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: StatefulBuilder(
            builder: (ctx, setSheet) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: _lightGray,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const Text(
                        'Filter Listings',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _darkGreen,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Listing Type',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: _darkText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final entry in const <Map<String, String>>[
                            {'v': 'all', 'l': 'All'},
                            {'v': 'sell', 'l': 'Sell'},
                            {'v': 'swap', 'l': 'Swap'},
                            {'v': 'free', 'l': 'Free'},
                          ])
                            _CategoryChip(
                              label: entry['l']!,
                              active: type == entry['v'],
                              onTap: () =>
                                  setSheet(() => type = entry['v']!),
                            ),
                        ],
                      ),
                      if (type == 'sell') ...[
                        const SizedBox(height: 18),
                        const Text(
                          'Price Range',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _darkText,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _minPriceController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: _filterFieldDecoration('Min Price'),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: _darkText,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _maxPriceController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: _filterFieldDecoration('Max Price'),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: _darkText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 18),
                      const Text(
                        'Sort By',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: _darkText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final entry in const <Map<String, String>>[
                            {'v': 'newest', 'l': 'Newest First'},
                            {'v': 'lowest', 'l': 'Lowest Price'},
                            {'v': 'highest', 'l': 'Highest Price'},
                          ])
                            _CategoryChip(
                              label: entry['l']!,
                              active: sort == entry['v'],
                              onTap: () =>
                                  setSheet(() => sort = entry['v']!),
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            _applyFilters(type, sort);
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _darkGreen,
                            foregroundColor: _white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Apply Filters',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () {
                            setSheet(() {
                              type = 'all';
                              sort = 'newest';
                              _minPriceController.clear();
                              _maxPriceController.clear();
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _darkGreen,
                            side: const BorderSide(
                              color: _darkGreen,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Reset',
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
            },
          ),
        );
      },
    );
  }

  InputDecoration _filterFieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _gray, fontSize: 13),
      prefixText: '\$ ',
      isDense: true,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _darkGreen, width: 1.5),
      ),
    );
  }

  void _onListingTap(ListingModel listing) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(listing: listing),
      ),
    );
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
          StreamBuilder<int>(
            stream: ChatService().getUnreadCount(),
            builder: (context, snapshot) {
              final int unreadCount = snapshot.data ?? 0;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none,
                        color: _darkText),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MessagesScreen(),
                        ),
                      );
                    },
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          unreadCount > 9 ? '9+' : '$unreadCount',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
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
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: _darkGreen),
                    )
                  : RefreshIndicator(
                      color: _darkGreen,
                      onRefresh: _loadListings,
                      child: _filteredListings.isEmpty
                          ? ListView(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.6,
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.store_outlined,
                                          size: 64,
                                          color: _gray,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          _searchQuery.isNotEmpty
                                              ? "No results found for '$_searchQuery'"
                                              : 'No listings yet',
                                          style: const TextStyle(
                                            color: _gray,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Be the first to post!',
                                          style: TextStyle(
                                            color: _gray,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : GridView.builder(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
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
                                final ListingModel listing =
                                    _filteredListings[index];
                                return _ListingCard(
                                  listing: listing,
                                  onTap: () => _onListingTap(listing),
                                );
                              },
                            ),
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
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) =>
                  setState(() => _searchQuery = value.trim()),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search for vintage, tech, furniture...',
                hintStyle: TextStyle(color: _gray, fontSize: 13),
              ),
              style: const TextStyle(fontSize: 13, color: _darkText),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.close, color: _gray, size: 18),
              ),
            ),
          GestureDetector(
            onTap: _openFilterSheet,
            behavior: HitTestBehavior.opaque,
            child: const Icon(Icons.tune, color: _darkGreen, size: 20),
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
                      child: StreamBuilder<bool>(
                        stream: FavoritesService().isFavorite(listing.id),
                        builder: (context, snapshot) {
                          final bool isSaved = snapshot.data ?? false;
                          return GestureDetector(
                            onTap: () =>
                                FavoritesService().toggleFavorite(listing.id),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: _white,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                isSaved
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 16,
                                color: isSaved ? _darkGreen : _darkText,
                              ),
                            ),
                          );
                        },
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
