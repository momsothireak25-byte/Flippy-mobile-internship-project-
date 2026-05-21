import 'package:flutter/material.dart';

import '../../widgets/flippy_bottom_nav.dart';

class AddListingScreen extends StatelessWidget {
  const AddListingScreen({super.key});

  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _darkText = Color(0xFF1B2B22);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _white,
      appBar: AppBar(
        backgroundColor: _darkGreen,
        foregroundColor: _white,
        surfaceTintColor: _darkGreen,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Add Listing',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: const Center(
        child: Text(
          'Coming Soon',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _darkText,
          ),
        ),
      ),
      bottomNavigationBar: const FlippyBottomNav(activeIndex: 2),
    );
  }
}
