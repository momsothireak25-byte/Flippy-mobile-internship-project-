import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/chat_service.dart';
import '../../widgets/flippy_bottom_nav.dart';
import 'chat_screen.dart';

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
  final ChatService _chatService = ChatService();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
            Expanded(child: _buildConversationsList()),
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

  Widget _buildConversationsList() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _chatService.getConversations(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Conversations error: ${snapshot.error}');
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Error loading conversations',
                textAlign: TextAlign.center,
                style: TextStyle(color: _gray, fontSize: 13),
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: _darkGreen),
          );
        }

        final String uid = FirebaseAuth.instance.currentUser?.uid ?? '';
        List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
            snapshot.data?.docs ?? const [];
        debugPrint('Conversations found: ${docs.length}');

        if (_query.isNotEmpty) {
          final String q = _query.toLowerCase();
          docs = docs.where((d) {
            final String title =
                ((d.data()['listingTitle'] as String?) ?? '').toLowerCase();
            return title.contains(q);
          }).toList();
        }

        if (docs.isEmpty) {
          return const _EmptyState();
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          itemCount: docs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final QueryDocumentSnapshot<Map<String, dynamic>> doc =
                docs[index];
            final Map<String, dynamic> data = doc.data();
            final String otherUserId = data['buyerId'] == uid
                ? (data['sellerId'] as String? ?? '')
                : (data['buyerId'] as String? ?? '');

            return _ConversationCard(
              conversationId: doc.id,
              otherUserId: otherUserId,
              listingId: (data['listingId'] as String?) ?? '',
              listingTitle: (data['listingTitle'] as String?) ?? '',
              lastMessage: (data['lastMessage'] as String?) ?? '',
              lastMessageTime:
                  (data['lastMessageTime'] as Timestamp?)?.toDate(),
              isRead: (data['isRead'] as bool?) ?? true,
            );
          },
        );
      },
    );
  }
}

class _ConversationCard extends StatelessWidget {
  const _ConversationCard({
    required this.conversationId,
    required this.otherUserId,
    required this.listingId,
    required this.listingTitle,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.isRead,
  });

  final String conversationId;
  final String otherUserId;
  final String listingId;
  final String listingTitle;
  final String lastMessage;
  final DateTime? lastMessageTime;
  final bool isRead;

  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _lightGreenFill = Color(0xFFF0F7F0);
  static const Color _avatarFill = Color(0xFFEFEFEF);

  String _formatTime(DateTime? t) {
    if (t == null) return '';
    final Duration diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${t.month}/${t.day}';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(otherUserId)
          .get(),
      builder: (context, snap) {
        final Map<String, dynamic> userData =
            snap.data?.data() ?? <String, dynamic>{};
        final String name = (userData['fullName'] as String?) ??
            (userData['username'] as String?) ??
            'User';
        final String? photoUrl = (userData['profileImage'] as String?) ??
            (userData['photoUrl'] as String?);

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () async {
              await FirebaseFirestore.instance
                  .collection('conversations')
                  .doc(conversationId)
                  .update({'isRead': true});
              if (!context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    conversationId: conversationId,
                    otherUserId: otherUserId,
                    listingTitle: listingTitle,
                    listingId: listingId,
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              decoration: BoxDecoration(
                color: !isRead ? _lightGreenFill : _white,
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
                        color: !isRead ? _darkGreen : Colors.transparent,
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _avatar(name, photoUrl),
                              const SizedBox(width: 12),
                              Expanded(child: _content(name)),
                              const SizedBox(width: 8),
                              _trailing(),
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
      },
    );
  }

  Widget _avatar(String name, String? photoUrl) {
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    return Container(
      width: 48,
      height: 48,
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
                placeholder: (_, _) => _avatarFallback(initial),
                errorWidget: (_, _, _) => _avatarFallback(initial),
              )
            : _avatarFallback(initial),
      ),
    );
  }

  Widget _avatarFallback(String initial) {
    return Container(
      color: _avatarFill,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: _darkText,
        ),
      ),
    );
  }

  Widget _content(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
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
          lastMessage.isEmpty ? 'Tap to start chatting' : lastMessage,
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
          'Re: $listingTitle',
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

  Widget _trailing() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _formatTime(lastMessageTime),
          style: const TextStyle(
            fontSize: 11,
            color: _gray,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        if (!isRead)
          Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: _darkGreen,
              shape: BoxShape.circle,
            ),
          )
        else
          const SizedBox(height: 12),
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
