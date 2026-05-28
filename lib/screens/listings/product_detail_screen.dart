import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/listing_model.dart';
import '../../services/chat_service.dart';
import '../../services/favorites_service.dart';
import '../home/home_screen.dart';
import '../messages/chat_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/seller_profile_screen.dart';
import 'edit_listing_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.listing});

  final ListingModel listing;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _bg = Color(0xFFF5F5F5);
  static const Color _lightGreenFill = Color(0xFFF0F7F0);
  static const Color _border = Color(0xFFE5E7EB);
  static const Color _swapOrange = Color(0xFFE07A1F);
  static const Color _freeBlue = Color(0xFF2563EB);
  static const Color _red = Color(0xFFD64545);
  static const Color _avatarFill = Color(0xFFEFEFEF);

  static const int _descriptionCollapsedLength = 140;

  bool _descriptionExpanded = false;
  bool _isDeleting = false;
  Map<String, dynamic>? _sellerData;

  ListingModel get _listing => widget.listing;

  @override
  void initState() {
    super.initState();
    _loadSellerData();
  }

  Future<void> _loadSellerData() async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(_listing.sellerId)
              .get();

      if (!mounted) return;
      setState(() {
        _sellerData = doc.data();
      });
    } catch (e) {
      debugPrint('Error loading seller: $e');
    }
  }

  bool get _isOwner {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    return uid != null && uid == _listing.sellerId;
  }

  Color get _badgeColor {
    switch (_listing.listingType) {
      case 'swap':
        return _swapOrange;
      case 'free':
        return _freeBlue;
      case 'sell':
      default:
        return _darkGreen;
    }
  }

  String get _badgeLabel {
    switch (_listing.listingType) {
      case 'swap':
        return 'SWAP';
      case 'free':
        return 'FREE';
      case 'sell':
      default:
        return 'SELL';
    }
  }

  Color get _priceColor {
    switch (_listing.listingType) {
      case 'swap':
        return _swapOrange;
      case 'free':
        return _freeBlue;
      case 'sell':
      default:
        return _darkGreen;
    }
  }

  String get _priceLabel {
    if (_listing.listingType == 'swap') return 'Trade';
    if (_listing.listingType == 'free') return '\$0';
    return '\$${_listing.price.toStringAsFixed(0)}';
  }

  Future<void> _contactSeller() async {
    try {
      final String conversationId =
          await ChatService().getOrCreateConversation(
        sellerId: _listing.sellerId,
        listingId: _listing.id,
        listingTitle: _listing.title,
        listingPrice: _listing.price,
        listingType: _listing.listingType,
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            conversationId: conversationId,
            otherUserId: _listing.sellerId,
            listingTitle: _listing.title,
            listingId: _listing.id,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _onViewProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SellerProfileScreen(sellerId: _listing.sellerId),
      ),
    );
  }

  void _onMyProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  void _onEditListing() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditListingScreen(listing: _listing),
      ),
    );
  }

  Future<void> _onDeleteListing() async {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Delete Listing',
          style: TextStyle(fontWeight: FontWeight.w800, color: _darkText),
        ),
        content: const Text(
          'Are you sure? This will permanently delete this listing.',
          style: TextStyle(color: _darkText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(foregroundColor: _gray),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteListing();
            },
            style: TextButton.styleFrom(foregroundColor: _red),
            child: const Text(
              'Delete',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteListing() async {
    try {
      setState(() => _isDeleting = true);

      await FirebaseFirestore.instance
          .collection('listings')
          .doc(_listing.id)
          .delete();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Listing deleted successfully!'),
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
      setState(() => _isDeleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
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
          'Product Detail',
          style: TextStyle(
            color: _darkGreen,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          StreamBuilder<bool>(
            stream: FavoritesService().isFavorite(_listing.id),
            builder: (context, snapshot) {
              final bool isSaved = snapshot.data ?? false;
              return IconButton(
                tooltip: isSaved ? 'Saved' : 'Save',
                onPressed: () =>
                    FavoritesService().toggleFavorite(_listing.id),
                icon: Icon(
                  isSaved ? Icons.favorite : Icons.favorite_border,
                  color: _darkGreen,
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildImage(),
              const SizedBox(height: 16),
              _buildInfoCard(),
              const SizedBox(height: 14),
              _buildDescriptionCard(),
              const SizedBox(height: 14),
              _buildSellerCard(),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 240,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: _listing.imageUrl,
              fit: BoxFit.cover,
              placeholder: (_, _) =>
                  Container(color: const Color(0xFFF3F4F6)),
              errorWidget: (_, _, _) => Container(
                color: const Color(0xFFF3F4F6),
                child: const Icon(
                  Icons.image_not_supported_outlined,
                  color: _gray,
                  size: 32,
                ),
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 90,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.fromRGBO(0, 0, 0, 0),
                      Color.fromRGBO(0, 0, 0, 0.45),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 14,
              bottom: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _badgeColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  _badgeLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: _white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return _card(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _listing.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _darkText,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _priceLabel,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: _priceColor,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.location_on, color: _darkGreen, size: 18),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  _listing.locationTag,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: _gray),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: _lightGreenFill,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _listing.category,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _darkGreen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard() {
    final String text = _listing.description;
    final bool needsToggle = text.length > _descriptionCollapsedLength;
    final String displayed = !needsToggle || _descriptionExpanded
        ? text
        : '${text.substring(0, _descriptionCollapsedLength).trimRight()}…';

    return _card(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Description',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 1.2,
            color: _darkGreen,
            width: 36,
          ),
          const SizedBox(height: 12),
          Text(
            displayed,
            style: const TextStyle(
              fontSize: 14,
              color: _gray,
              height: 1.55,
            ),
          ),
          if (needsToggle) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () =>
                  setState(() => _descriptionExpanded = !_descriptionExpanded),
              behavior: HitTestBehavior.opaque,
              child: Text(
                _descriptionExpanded ? 'Show less' : 'Show more',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _darkGreen,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSellerCard() {
    final bool owner = _isOwner;

    final String? photoUrl = _sellerData?['profileImage'] as String?;
    final String name = (_sellerData?['fullName'] as String?) ??
        (_sellerData?['username'] as String?) ??
        'Seller';
    final dynamic createdRaw = _sellerData?['createdAt'];
    final String memberSince = createdRaw is Timestamp
        ? 'Member since ${createdRaw.toDate().year}'
        : 'Member since 2024';

    return _card(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _darkGreen, width: 2),
            ),
            child: ClipOval(
              child: photoUrl != null && photoUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: photoUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => _avatarFallback(),
                      errorWidget: (_, _, _) => _avatarFallback(),
                    )
                  : _avatarFallback(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  memberSince,
                  style: const TextStyle(fontSize: 12, color: _gray),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: owner ? _onMyProfile : _onViewProfile,
            style: OutlinedButton.styleFrom(
              foregroundColor: _darkGreen,
              side: const BorderSide(color: _darkGreen, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            child: Text(
              owner ? 'My Profile' : 'View Profile',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatarFallback() {
    return Container(
      color: _avatarFill,
      alignment: Alignment.center,
      child: const Icon(Icons.person, color: _darkText, size: 24),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: const BoxDecoration(
        color: _white,
        border: Border(top: BorderSide(color: _border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: _isOwner ? _ownerActions() : _contactButton(),
        ),
      ),
    );
  }

  Widget _contactButton() {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: _contactSeller,
        style: ElevatedButton.styleFrom(
          backgroundColor: _darkGreen,
          foregroundColor: _white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Contact Seller',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _ownerActions() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isDeleting ? null : _onEditListing,
              style: ElevatedButton.styleFrom(
                backgroundColor: _darkGreen,
                foregroundColor: _white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Edit Listing',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SizedBox(
            height: 52,
            child: OutlinedButton(
              onPressed: _isDeleting ? null : _onDeleteListing,
              style: OutlinedButton.styleFrom(
                foregroundColor: _red,
                side: const BorderSide(color: _red, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isDeleting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(_red),
                      ),
                    )
                  : const Text(
                      'Delete',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
              ),
            ),
          ),
        ),
      ],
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
