import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _bg = Color(0xFFF5F5F5);
  static const Color _border = Color(0xFFEFEFEF);
  static const Color _red = Color(0xFFD64545);

  bool _notificationsEnabled = true;
  bool _loadingPrefs = true;
  bool _savingNotifications = false;
  bool _sendingResetEmail = false;
  bool _deletingAccount = false;
  bool _loggingOut = false;

  String? get _email => FirebaseAuth.instance.currentUser?.email;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    try {
      final String? uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        if (mounted) setState(() => _loadingPrefs = false);
        return;
      }
      final DocumentSnapshot<Map<String, dynamic>> doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final Map<String, dynamic>? data = doc.data();
      if (!mounted) return;
      setState(() {
        _notificationsEnabled =
            (data?['notificationsEnabled'] as bool?) ?? true;
        _loadingPrefs = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingPrefs = false);
    }
  }

  Future<void> _setNotifications(bool value) async {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    setState(() {
      _notificationsEnabled = value;
      _savingNotifications = true;
    });
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({'notificationsEnabled': value}, SetOptions(merge: true));
    } catch (e) {
      if (!mounted) return;
      setState(() => _notificationsEnabled = !value);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _savingNotifications = false);
    }
  }

  Future<void> _onEditProfile() {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
  }

  Future<void> _onChangePassword() async {
    final String? email = _email;
    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No email on file for this account.'),
        ),
      );
      return;
    }
    setState(() => _sendingResetEmail = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset email sent!'),
          backgroundColor: _darkGreen,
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
    } finally {
      if (mounted) setState(() => _sendingResetEmail = false);
    }
  }

  void _showInfoSheet(String title, String body) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: _border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _darkGreen,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 14,
                    color: _darkText,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _darkGreen,
                      foregroundColor: _white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Close',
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
    );
  }

  Future<void> _onDeleteAccount() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Delete Account',
          style: TextStyle(fontWeight: FontWeight.w800, color: _darkText),
        ),
        content: const Text(
          'Are you sure? This cannot be undone.',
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
              'Delete',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _deletingAccount = true);
    try {
      final String uid = FirebaseAuth.instance.currentUser!.uid;

      final QuerySnapshot<Map<String, dynamic>> listings =
          await FirebaseFirestore.instance
              .collection('listings')
              .where('sellerId', isEqualTo: uid)
              .get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in listings.docs) {
        await doc.reference.delete();
      }

      final QuerySnapshot<Map<String, dynamic>> conversations =
          await FirebaseFirestore.instance
              .collection('conversations')
              .where('participants', arrayContains: uid)
              .get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in conversations.docs) {
        await doc.reference.delete();
      }

      final QuerySnapshot<Map<String, dynamic>> favorites =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .collection('favorites')
              .get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in favorites.docs) {
        await doc.reference.delete();
      }

      await FirebaseFirestore.instance.collection('users').doc(uid).delete();

      await FirebaseAuth.instance.currentUser!.delete();

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting account: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _deletingAccount = false);
    }
  }

  Future<void> _onLogout() async {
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

    setState(() => _loggingOut = true);
    try {
      await AuthService().logout();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loggingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool busy = _deletingAccount || _loggingOut;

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
          'Settings',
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
              _sectionLabel('ACCOUNT'),
              _card(
                child: Column(
                  children: [
                    _row(
                      icon: Icons.person_outline,
                      label: 'Edit Profile',
                      onTap: busy ? null : _onEditProfile,
                    ),
                    _divider(),
                    _row(
                      icon: Icons.lock_outline,
                      label: 'Change Password',
                      onTap: busy || _sendingResetEmail
                          ? null
                          : _onChangePassword,
                      trailing: _sendingResetEmail
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(_darkGreen),
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _sectionLabel('PREFERENCES'),
              _card(
                child: _row(
                  icon: Icons.notifications_outlined,
                  label: 'Notifications',
                  onTap: null,
                  trailing: _loadingPrefs
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(_darkGreen),
                          ),
                        )
                      : Switch(
                          value: _notificationsEnabled,
                          activeThumbColor: _darkGreen,
                          onChanged: _savingNotifications
                              ? null
                              : (v) => _setNotifications(v),
                        ),
                ),
              ),
              const SizedBox(height: 18),
              _sectionLabel('ABOUT'),
              _card(
                child: Column(
                  children: [
                    _row(
                      icon: Icons.info_outline,
                      label: 'Version',
                      onTap: null,
                      trailing: const Text(
                        '1.0.0',
                        style: TextStyle(fontSize: 13, color: _gray),
                      ),
                    ),
                    _divider(),
                    _row(
                      icon: Icons.description_outlined,
                      label: 'Terms of Service',
                      onTap: () => _showInfoSheet(
                        'Terms of Service',
                        'These are placeholder Terms of Service. By using Flippy you '
                            'agree to use the marketplace in good faith and to follow '
                            'community guidelines. The full terms will appear here.',
                      ),
                    ),
                    _divider(),
                    _row(
                      icon: Icons.shield_outlined,
                      label: 'Privacy Policy',
                      onTap: () => _showInfoSheet(
                        'Privacy Policy',
                        'This is a placeholder Privacy Policy. Flippy stores account '
                            'and listing data needed to run the marketplace and does '
                            'not sell your information. The full policy will appear here.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _sectionLabel('DANGER ZONE'),
              _card(
                child: _row(
                  icon: Icons.delete_outline,
                  label: 'Delete Account',
                  iconColor: _red,
                  labelColor: _red,
                  onTap: busy ? null : _onDeleteAccount,
                  trailing: _deletingAccount
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(_red),
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 50,
                child: OutlinedButton(
                  onPressed: busy ? null : _onLogout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _red,
                    side: const BorderSide(color: _red, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _loggingOut
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor: AlwaysStoppedAnimation<Color>(_red),
                          ),
                        )
                      : const Text(
                          'Log Out',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: _gray,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: child,
      ),
    );
  }

  Widget _row({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    Widget? trailing,
    Color iconColor = _darkGreen,
    Color labelColor = _darkText,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(icon, color: iconColor, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: labelColor,
                    ),
                  ),
                ),
                trailing ??
                    Icon(
                      Icons.chevron_right,
                      color: labelColor == _red ? _red : _gray,
                      size: 22,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.only(left: 52),
      child: Divider(height: 1, thickness: 1, color: _border),
    );
  }
}
