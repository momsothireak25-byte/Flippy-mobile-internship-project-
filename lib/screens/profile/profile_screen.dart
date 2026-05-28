import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/listing_model.dart';
import '../../services/auth_service.dart';
import '../../services/favorites_service.dart';
import '../../widgets/flippy_bottom_nav.dart';
import '../auth/login_screen.dart';
import '../listings/product_detail_screen.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _bg = Color(0xFFF5F5F5);
  static const Color _lightGreenFill = Color(0xFFF0F7F0);
  static const Color _divider = Color(0xFFEFEFEF);
  static const Color _red = Color(0xFFD64545);
  static const Color _avatarFill = Color(0xFFEFEFEF);

  final ImagePicker _imagePicker = ImagePicker();

  bool _isLoading = true;
  bool _uploadingAvatar = false;
  Map<String, dynamic>? _userData;
  List<ListingModel> _myListings = <ListingModel>[];
  List<ListingModel> _savedListings = <ListingModel>[];
  late final TabController _tabController;

  String get _fullName =>
      (_userData?['fullName'] as String?) ??
      FirebaseAuth.instance.currentUser?.displayName ??
      'User';

  String get _bio => (_userData?['bio'] as String?) ?? 'No bio yet';

  String get _location =>
      (_userData?['location'] as String?) ?? 'Location not set';

  String get _email =>
      (_userData?['email'] as String?) ??
      FirebaseAuth.instance.currentUser?.email ??
      '';

  String? get _photoUrl =>
      (_userData?['profileImage'] as String?) ??
      (_userData?['photoUrl'] as String?) ??
      FirebaseAuth.instance.currentUser?.photoURL;

  int get _memberSinceYear =>
      FirebaseAuth.instance.currentUser?.metadata.creationTime?.year ?? 2024;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadUserData();
    _loadMyListings();
    _loadSavedListings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedListings() async {
    try {
      final List<String> ids = await FavoritesService().getFavoriteIds();
      if (ids.isEmpty) {
        if (!mounted) return;
        setState(() => _savedListings = <ListingModel>[]);
        return;
      }

      final QuerySnapshot<Map<String, dynamic>> snap =
          await FirebaseFirestore.instance
              .collection('listings')
              .where(FieldPath.documentId, whereIn: ids)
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
      setState(() => _savedListings = listings);
    } catch (e) {
      debugPrint('Error loading saved listings: $e');
    }
  }

  Future<void> _loadUserData() async {
    try {
      final String uid = FirebaseAuth.instance.currentUser!.uid;
      final DocumentSnapshot<Map<String, dynamic>> doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .get();
      if (!mounted) return;
      setState(() {
        _userData = doc.data();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMyListings() async {
    try {
      final String uid = FirebaseAuth.instance.currentUser!.uid;
      final QuerySnapshot<Map<String, dynamic>> snap =
          await FirebaseFirestore.instance
              .collection('listings')
              .where('sellerId', isEqualTo: uid)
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
      setState(() => _myListings = listings);
    } catch (e) {
      debugPrint('Error loading listings: $e');
    }
  }

  Future<void> _changeAvatar() async {
    if (_uploadingAvatar) return;
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
      );
      if (picked == null) return;

      setState(() => _uploadingAvatar = true);

      final Reference ref = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('${user.uid}.jpg');
      await ref.putFile(File(picked.path));
      final String url = await ref.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({'photoUrl': url}, SetOptions(merge: true));
      await user.updatePhotoURL(url);

      if (!mounted) return;
      setState(() {
        _userData = <String, dynamic>{
          ...?_userData,
          'profileImage': url,
          'photoUrl': url,
        };
        _uploadingAvatar = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploadingAvatar = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update photo: $e')),
      );
    }
  }

  Future<void> _confirmLogout() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Log out',
          style: TextStyle(fontWeight: FontWeight.w800, color: _darkText),
        ),
        content: const Text(
          'Are you sure you want to log out?',
          style: TextStyle(color: _darkText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: TextButton.styleFrom(foregroundColor: _gray),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: _red),
            child: const Text(
              'Log Out',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _onEditProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    ).then((_) {
      if (!mounted) return;
      _loadUserData();
      _loadMyListings();
    });
  }

  void _openListing(ListingModel listing) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(listing: listing),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _darkGreen,
        surfaceTintColor: _darkGreen,
        foregroundColor: _white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: const Padding(
          padding: EdgeInsets.only(left: 16),
          child: Icon(Icons.ac_unit, color: _white, size: 24),
        ),
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: _white,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: _white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: _darkGreen),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeaderCard(),
                    const SizedBox(height: 16),
                    _buildTabBar(),
                    const SizedBox(height: 12),
                    _buildTabBarView(context),
                    const SizedBox(height: 16),
                    _buildLogoutCard(),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: const FlippyBottomNav(activeIndex: 4),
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
          Text(
            _fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _bio,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: _gray,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, color: _darkGreen, size: 16),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  _location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: _gray),
                ),
              ),
            ],
          ),
          if (_email.isNotEmpty) ...[
            const SizedBox(height: 4),
            Center(
              child: Text(
                _email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: _gray,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Divider(color: _divider, height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _statChip('${_myListings.length} Listings')),
              const SizedBox(width: 8),
              Expanded(child: _statChip('Member since $_memberSinceYear')),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _onEditProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: _darkGreen,
                foregroundColor: _white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Edit Profile',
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
    return GestureDetector(
      onTap: _uploadingAvatar ? null : _changeAvatar,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 108,
        height: 108,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 108,
              height: 108,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _darkGreen, width: 3),
              ),
              child: ClipOval(
                child: _photoUrl != null && _photoUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: _photoUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => _avatarFallback(),
                        errorWidget: (_, _, _) => _avatarFallback(),
                      )
                    : _avatarFallback(),
              ),
            ),
            if (_uploadingAvatar)
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.fromRGBO(0, 0, 0, 0.35),
                  ),
                  alignment: Alignment.center,
                  child: const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      valueColor: AlwaysStoppedAnimation<Color>(_white),
                    ),
                  ),
                ),
              ),
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: _darkGreen,
                  shape: BoxShape.circle,
                  border: Border.all(color: _white, width: 2),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.camera_alt,
                  color: _white,
                  size: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarFallback() {
    final String initials = _initialsFrom(_fullName);
    return Container(
      color: _avatarFill,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: _darkText,
        ),
      ),
    );
  }

  String _initialsFrom(String name) {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    final String a = parts.isNotEmpty && parts[0].isNotEmpty ? parts[0][0] : '';
    final String b = parts.length > 1 && parts[1].isNotEmpty ? parts[1][0] : '';
    final String result = (a + b).toUpperCase();
    return result.isEmpty ? 'F' : result;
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

  Widget _buildTabBar() {
    return _card(
      padding: EdgeInsets.zero,
      child: TabBar(
        controller: _tabController,
        indicatorColor: _darkGreen,
        indicatorWeight: 3,
        labelColor: _darkGreen,
        unselectedLabelColor: _gray,
        labelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        tabs: const [
          Tab(text: 'My Listings'),
          Tab(text: 'Saved'),
        ],
      ),
    );
  }

  Widget _buildTabBarView(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final double cardWidth = (width - 32 - 12) / 2;
    final double cardHeight = cardWidth / 0.6;
    final int myRows = (_myListings.length / 2).ceil();
    final int savedRows = (_savedListings.length / 2).ceil();
    final int maxRows = myRows > savedRows ? myRows : savedRows;
    final double gridHeight = maxRows == 0
        ? 0
        : maxRows * cardHeight + (maxRows - 1) * 12;
    final double tabHeight = gridHeight < 260 ? 260 : gridHeight;

    return SizedBox(
      height: tabHeight,
      child: TabBarView(
        controller: _tabController,
        children: [
          _myListingsTab(),
          _savedListingsTab(),
        ],
      ),
    );
  }

  Widget _myListingsTab() {
    if (_myListings.isEmpty) {
      return _card(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.inventory_2_outlined, size: 48, color: _gray),
            SizedBox(height: 10),
            Text(
              'No listings yet',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Tap + to post your first listing',
              style: TextStyle(fontSize: 12, color: _gray),
            ),
          ],
        ),
      );
    }
    return _gridFor(_myListings);
  }

  Widget _savedListingsTab() {
    if (_savedListings.isEmpty) {
      return _card(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.favorite_border, size: 48, color: _gray),
            SizedBox(height: 12),
            Text(
              'No saved listings yet',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: _darkText,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Tap the heart icon on any listing to save it',
              style: TextStyle(fontSize: 12, color: _gray),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    return _gridFor(_savedListings);
  }

  Widget _gridFor(List<ListingModel> items) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.6,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final ListingModel listing = items[index];
        return _ProfileListingCard(
          listing: listing,
          onTap: () => _openListing(listing),
        );
      },
    );
  }

  Widget _buildLogoutCard() {
    return _card(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _confirmLogout,
          borderRadius: BorderRadius.circular(14),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Icon(Icons.logout, color: _red, size: 22),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Log Out',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _red,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: _red, size: 22),
              ],
            ),
          ),
        ),
      ),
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

class _ProfileListingCard extends StatelessWidget {
  const _ProfileListingCard({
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
