import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../models/listing_model.dart';
import '../listings/product_detail_screen.dart';

class SellerProfileScreen extends StatefulWidget {
  const SellerProfileScreen({super.key, required this.sellerId});

  final String sellerId;

  @override
  State<SellerProfileScreen> createState() => _SellerProfileScreenState();
}

class _SellerProfileScreenState extends State<SellerProfileScreen> {
  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _bg = Color(0xFFF5F5F5);
  static const Color _lightGreenFill = Color(0xFFF0F7F0);
  static const Color _divider = Color(0xFFEFEFEF);
  static const Color _avatarFill = Color(0xFFEFEFEF);

  static const String _sellerName = 'Marcus Thorne';
  static const String _sellerBio =
      'Selling vintage and retro items in Phnom Penh 📷';
  static const String _sellerLocation = 'Toul Kork, Phnom Penh';
  static const String _memberSince = 'Member since 2023';
  static const int _listingCount = 8;

  late final List<_MockListing> _listings = const <_MockListing>[
    _MockListing(
      id: 's1',
      title: 'Retro Headphones',
      price: 65,
      locationTag: 'Toul Kork, 1.4mi',
      imageUrl: 'https://picsum.photos/seed/headphones/400/400',
      listingType: 'sell',
      description: 'Over-ear retro headphones in great working condition.',
      category: 'Electronics',
    ),
    _MockListing(
      id: 's2',
      title: 'Polaroid Camera',
      price: 90,
      locationTag: 'Toul Kork, 1.4mi',
      imageUrl: 'https://picsum.photos/seed/polaroid/400/400',
      listingType: 'sell',
      description: 'Instant camera, comes with one film pack.',
      category: 'Electronics',
    ),
    _MockListing(
      id: 's3',
      title: 'Wooden Crate',
      price: 0,
      locationTag: 'Toul Kork, 1.4mi',
      imageUrl: 'https://picsum.photos/seed/crate/400/400',
      listingType: 'swap',
      description: 'Sturdy wooden crate, open to trades.',
      category: 'Furniture',
    ),
    _MockListing(
      id: 's4',
      title: 'Vintage Posters',
      price: 0,
      locationTag: 'Toul Kork, 1.4mi',
      imageUrl: 'https://picsum.photos/seed/posters/400/400',
      listingType: 'free',
      description: 'Free vintage posters, pickup only.',
      category: 'Books',
    ),
  ];

  void _onMessageSeller() {
    debugPrint('Messaging: $_sellerName');
  }

  void _onListingTap(_MockListing listing) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          listing: ListingModel(
            id: listing.id,
            title: listing.title,
            description: listing.description,
            price: listing.price,
            category: listing.category,
            listingType: listing.listingType,
            locationTag: listing.locationTag,
            imageUrl: listing.imageUrl,
            sellerId: widget.sellerId,
            createdAt: DateTime.now(),
          ),
        ),
      ),
    );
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
          _sellerName,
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
              _buildHeaderCard(),
              const SizedBox(height: 16),
              _buildSectionHeader(),
              const SizedBox(height: 12),
              _buildListingsGrid(),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return _card(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: _buildAvatar()),
          const SizedBox(height: 14),
          const Text(
            _sellerName,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            _sellerBio,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: _gray,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.location_on, color: _darkGreen, size: 16),
              SizedBox(width: 4),
              Flexible(
                child: Text(
                  _sellerLocation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: _gray),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: _divider, height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _statChip('$_listingCount Listings')),
              const SizedBox(width: 10),
              Expanded(child: _statChip(_memberSince)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _onMessageSeller,
              style: ElevatedButton.styleFrom(
                backgroundColor: _darkGreen,
                foregroundColor: _white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Message Seller',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 108,
      height: 108,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _darkGreen, width: 3),
      ),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: _avatarFill,
        ),
        alignment: Alignment.center,
        child: const Text(
          'MT',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: _darkText,
          ),
        ),
      ),
    );
  }

  Widget _statChip(String label) {
    return Container(
      height: 32,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: _lightGreenFill,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: _darkGreen,
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return _card(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Listings',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: _darkText,
              ),
            ),
          ),
          Text(
            '$_listingCount items',
            style: const TextStyle(fontSize: 12, color: _gray),
          ),
        ],
      ),
    );
  }

  Widget _buildListingsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.6,
      ),
      itemCount: _listings.length,
      itemBuilder: (context, index) {
        final _MockListing listing = _listings[index];
        return _SellerListingCard(
          listing: listing,
          onTap: () => _onListingTap(listing),
        );
      },
    );
  }

  Widget _card({required Widget child, required EdgeInsets padding}) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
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
}

class _MockListing {
  const _MockListing({
    required this.id,
    required this.title,
    required this.price,
    required this.locationTag,
    required this.imageUrl,
    required this.listingType,
    required this.description,
    required this.category,
  });

  final String id;
  final String title;
  final double price;
  final String locationTag;
  final String imageUrl;
  final String listingType;
  final String description;
  final String category;
}

class _SellerListingCard extends StatelessWidget {
  const _SellerListingCard({required this.listing, required this.onTap});

  final _MockListing listing;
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
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.04),
              blurRadius: 12,
              offset: Offset(0, 4),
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
                      placeholder: (_, _) => Container(
                        color: const Color(0xFFF3F4F6),
                      ),
                      errorWidget: (_, _, _) => Container(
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
                        color: _darkGreen,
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
