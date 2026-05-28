import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flippy/services/cloudinary_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _bg = Color(0xFFF5F5F5);
  static const Color _border = Color(0xFFE5E7EB);
  static const Color _disabledFill = Color(0xFFF3F4F6);
  static const Color _disabledText = Color(0xFFB0B0B0);
  static const Color _avatarFill = Color(0xFFEFEFEF);

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _loading = true;
  bool _isSaving = false;
  String? _photoUrl;
  File? _newPhotoFile;
  bool _isUploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    Map<String, dynamic> data = const <String, dynamic>{};
    try {
      final DocumentSnapshot<Map<String, dynamic>> snap = await FirebaseFirestore
          .instance
          .collection('users')
          .doc(user.uid)
          .get();
      data = snap.data() ?? const <String, dynamic>{};
    } catch (_) {
      // fall through to auth-only defaults
    }

    if (!mounted) return;
    setState(() {
      _nameController.text = (data['fullName'] as String?) ??
          user.displayName ??
          '';
      _usernameController.text = (data['username'] as String?) ?? '';
      _bioController.text = (data['bio'] as String?) ?? '';
      _locationController.text = (data['location'] as String?) ?? '';
      _emailController.text = (data['email'] as String?) ?? user.email ?? '';
      _photoUrl = (data['profileImage'] as String?) ??
          (data['photoUrl'] as String?) ??
          user.photoURL;
      _loading = false;
    });
  }

  Future<void> _pickPhoto() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 800,
      );
      if (picked == null) return;
      final File file = File(picked.path);
      setState(() => _newPhotoFile = file);
      await _uploadProfilePicture(file);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick photo: $e')),
      );
    }
  }

  Future<void> _uploadProfilePicture(File imageFile) async {
    try {
      setState(() => _isUploadingPhoto = true);

      final String? downloadUrl =
          await CloudinaryService.uploadImage(imageFile);

      if (downloadUrl == null) {
        throw Exception('Failed to upload image to Cloudinary');
      }

      final String uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({'profileImage': downloadUrl}, SetOptions(merge: true));

      if (!mounted) return;
      setState(() {
        _photoUrl = downloadUrl;
        _isUploadingPhoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile picture updated!'),
          backgroundColor: Color(0xFF1A5C2A),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploadingPhoto = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error uploading photo: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;

    try {
      setState(() => _isSaving = true);

      final String uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({
            'username': _usernameController.text.trim(),
            'fullName': _nameController.text.trim(),
            'bio': _bioController.text.trim(),
            'location': _locationController.text.trim(),
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      await FirebaseAuth.instance.currentUser!
          .updateDisplayName(_nameController.text.trim());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Color(0xFF1A5C2A),
        ),
      );

      Navigator.of(context).pop();
    } catch (e) {
      debugPrint('SAVE ERROR: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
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
          'Edit Profile',
          style: TextStyle(
            color: _darkGreen,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: _darkGreen),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPhotoCard(),
                    const SizedBox(height: 14),
                    _buildFieldCard(
                      label: 'Full Name',
                      child: TextField(
                        controller: _nameController,
                        decoration: _fieldDecoration('Your full name'),
                        style: const TextStyle(
                          fontSize: 14,
                          color: _darkText,
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildFieldCard(
                      label: 'Username',
                      child: TextField(
                        controller: _usernameController,
                        decoration: _fieldDecoration('e.g. flippy_user'),
                        style: const TextStyle(
                          fontSize: 14,
                          color: _darkText,
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildFieldCard(
                      label: 'Bio',
                      child: TextField(
                        controller: _bioController,
                        minLines: 3,
                        maxLines: 5,
                        decoration: _fieldDecoration(
                          'Tell people about yourself...',
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          color: _darkText,
                        ),
                        textInputAction: TextInputAction.newline,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildFieldCard(
                      label: 'Location',
                      child: TextField(
                        controller: _locationController,
                        decoration: _fieldDecoration(
                          'e.g. Toul Kork, Phnom Penh',
                          prefixIcon: const Icon(
                            Icons.location_on_outlined,
                            color: _darkGreen,
                            size: 20,
                          ),
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          color: _darkText,
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildFieldCard(
                      label: 'Email',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _emailController,
                            enabled: false,
                            decoration: _fieldDecoration(
                              '',
                              enabled: false,
                            ),
                            style: const TextStyle(
                              fontSize: 14,
                              color: _disabledText,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Row(
                            children: [
                              Icon(Icons.lock_outline,
                                  size: 12, color: _gray),
                              SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Email cannot be changed here for security',
                                  style: TextStyle(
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
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _save,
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
                        child: _isSaving
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(_white),
                                ),
                              )
                            : const Text(
                                'Save Changes',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPhotoCard() {
    return _card(
      child: Column(
        children: [
          GestureDetector(
            onTap: _isUploadingPhoto ? null : _pickPhoto,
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
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _avatarImage(),
                          if (_isUploadingPhoto)
                            Container(
                              color: const Color.fromRGBO(0, 0, 0, 0.45),
                              alignment: Alignment.center,
                              child: const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(_white),
                                ),
                              ),
                            ),
                        ],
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
          ),
          const SizedBox(height: 10),
          const Text(
            'Tap to change photo',
            style: TextStyle(fontSize: 12, color: _gray),
          ),
        ],
      ),
    );
  }

  Widget _avatarImage() {
    if (_newPhotoFile != null) {
      return Image.file(_newPhotoFile!, fit: BoxFit.cover);
    }
    if (_photoUrl != null && _photoUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: _photoUrl!,
        fit: BoxFit.cover,
        placeholder: (_, _) => _avatarFallback(),
        errorWidget: (_, _, _) => _avatarFallback(),
      );
    }
    return _avatarFallback();
  }

  Widget _avatarFallback() {
    final String initials = _initialsFrom(_nameController.text);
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

  InputDecoration _fieldDecoration(
    String hint, {
    Widget? prefixIcon,
    bool enabled = true,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 14),
      isDense: true,
      filled: true,
      fillColor: enabled ? _white : _disabledFill,
      prefixIcon: prefixIcon,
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
