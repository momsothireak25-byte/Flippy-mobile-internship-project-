import 'package:flutter/material.dart';

import '../../widgets/flippy_bottom_nav.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _bg = Color(0xFFF5F5F5);
  static const Color _border = Color(0xFFE5E7EB);

  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  final List<_Conversation> _conversations = const <_Conversation>[
    _Conversation(
      name: 'Sarah Jenkins',
      lastMessage: 'Is the camera still available?',
      itemName: 'Vintage Film Camera',
      timestamp: '2m ago',
      unreadCount: 1,
    ),
    _Conversation(
      name: 'Marcus Thorne',
      lastMessage: 'I can meet at TK Campus at 5pm',
      itemName: 'Retro Headphones',
      timestamp: '15m ago',
      unreadCount: 0,
    ),
    _Conversation(
      name: 'Elena Rodriguez',
      lastMessage: 'Thanks for the quick swap!',
      itemName: 'Ceramic Vase',
      timestamp: 'Yesterday',
      unreadCount: 0,
    ),
    _Conversation(
      name: 'David Chen',
      lastMessage: "What's the lowest you'll go?",
      itemName: 'Designer Desk Lamp',
      timestamp: '2h ago',
      unreadCount: 0,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_Conversation> get _filtered {
    if (_query.isEmpty) return _conversations;
    final String q = _query.toLowerCase();
    return _conversations
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.itemName.toLowerCase().contains(q))
        .toList();
  }

  void _onConversationTap(_Conversation c) {
    debugPrint('Opening conversation with: ${c.name}');
  }

  @override
  Widget build(BuildContext context) {
    final List<_Conversation> items = _filtered;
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
          'Messages',
          style: TextStyle(
            color: _white,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: _white),
            onPressed: () => debugPrint('Search tapped'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none, color: _white),
            onPressed: () => debugPrint('Notifications tapped'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: _buildSearchBar(),
            ),
            Expanded(
              child: items.isEmpty
                  ? const _EmptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final _Conversation c = items[index];
                        return _ConversationCard(
                          conversation: c,
                          onTap: () => _onConversationTap(c),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const FlippyBottomNav(activeIndex: 3),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _border),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          const Icon(Icons.search, color: _darkGreen, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Search conversations...',
                hintStyle: TextStyle(color: _gray, fontSize: 13),
              ),
              style: const TextStyle(fontSize: 13, color: _darkText),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                _searchController.clear();
                setState(() => _query = '');
              },
              child: const Icon(Icons.close, color: _gray, size: 18),
            ),
        ],
      ),
    );
  }
}

class _Conversation {
  const _Conversation({
    required this.name,
    required this.lastMessage,
    required this.itemName,
    required this.timestamp,
    required this.unreadCount,
  });

  final String name;
  final String lastMessage;
  final String itemName;
  final String timestamp;
  final int unreadCount;

  bool get isUnread => unreadCount > 0;
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({
    required this.conversation,
    required this.onTap,
  });

  final _Conversation conversation;
  final VoidCallback onTap;

  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _lightGreenFill = Color(0xFFF0F7F0);
  static const Color _avatarFill = Color(0xFFEFEFEF);

  String get _initials {
    final List<String> parts = conversation.name.trim().split(RegExp(r'\s+'));
    final String a = parts.isNotEmpty && parts[0].isNotEmpty ? parts[0][0] : '';
    final String b = parts.length > 1 && parts[1].isNotEmpty ? parts[1][0] : '';
    return (a + b).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bool unread = conversation.isUnread;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            color: unread ? _lightGreenFill : _white,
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
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 4,
                    color: unread ? _darkGreen : Colors.transparent,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _avatar(),
                          const SizedBox(width: 12),
                          Expanded(child: _content()),
                          const SizedBox(width: 8),
                          _trailing(unread),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatar() {
    return Container(
      width: 48,
      height: 48,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _darkGreen, width: 2),
      ),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: _avatarFill,
        ),
        alignment: Alignment.center,
        child: Text(
          _initials,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: _darkText,
          ),
        ),
      ),
    );
  }

  Widget _content() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          conversation.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: _darkText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          conversation.lastMessage,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            color: _gray,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Re: ${conversation.itemName}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _darkGreen,
          ),
        ),
      ],
    );
  }

  Widget _trailing(bool unread) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          conversation.timestamp,
          style: const TextStyle(
            fontSize: 11,
            color: _gray,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        if (unread)
          Container(
            constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: const BoxDecoration(
              color: _darkGreen,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '${conversation.unreadCount}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: _white,
              ),
            ),
          )
        else
          const SizedBox(height: 20),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
          decoration: BoxDecoration(
            color: _white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.05),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.mail_outline,
                color: _darkGreen,
                size: 56,
              ),
              SizedBox(height: 14),
              Text(
                'No messages yet',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _darkText,
                ),
              ),
              SizedBox(height: 6),
              Text(
                "When you contact a seller you'll see your conversations here",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: _gray,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
