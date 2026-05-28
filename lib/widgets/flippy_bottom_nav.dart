import 'package:flutter/material.dart';

import '../screens/home/home_screen.dart';
import '../screens/listings/add_listing_screen.dart';
import '../screens/listings/my_listings_screen.dart';
import '../screens/messages/messages_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../services/chat_service.dart';

class FlippyBottomNav extends StatelessWidget {
  const FlippyBottomNav({super.key, required this.activeIndex});

  final int activeIndex;

  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _border = Color(0xFFE5E7EB);

  void _onTap(BuildContext context, int index) {
    if (index == activeIndex) return;

    Widget target;
    switch (index) {
      case 0:
        target = const HomeScreen();
        break;
      case 1:
        target = const MyListingsScreen();
        break;
      case 2:
        target = const AddListingScreen();
        break;
      case 3:
        target = const MessagesScreen();
        break;
      case 4:
        target = const ProfileScreen();
        break;
      default:
        return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => target),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _white,
        border: Border(top: BorderSide(color: _border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              _item(context, 0, Icons.home, 'Home'),
              _item(context, 1, Icons.grid_view, 'My Listings'),
              _item(context, 2, Icons.add, 'Add'),
              _item(context, 3, Icons.chat_bubble_outline, 'Messages'),
              _item(context, 4, Icons.person_outline, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, int index, IconData icon, String label) {
    final bool active = index == activeIndex;
    final Color color = active ? _darkGreen : _gray;
    final Widget iconWidget = index == 3
        ? _messagesIconWithBadge(icon, color)
        : Icon(icon, color: color, size: 22);
    return Expanded(
      child: InkWell(
        onTap: () => _onTap(context, index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            iconWidget,
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.visible,
              softWrap: false,
              style: TextStyle(
                fontSize: 9,
                color: color,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _messagesIconWithBadge(IconData icon, Color color) {
    return StreamBuilder<int>(
      stream: ChatService().getUnreadCount(),
      builder: (context, snapshot) {
        final int count = snapshot.data ?? 0;
        return SizedBox(
          width: 28,
          height: 24,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(child: Icon(icon, color: color, size: 22)),
              if (count > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    constraints: const BoxConstraints(
                      minWidth: 14,
                      minHeight: 14,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      count > 9 ? '9+' : '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
