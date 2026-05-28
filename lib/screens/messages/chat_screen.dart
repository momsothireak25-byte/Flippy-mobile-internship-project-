import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/listing_model.dart';
import '../../services/chat_service.dart';
import '../listings/product_detail_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.otherUserId,
    required this.listingTitle,
    required this.listingId,
  });

  final String conversationId;
  final String otherUserId;
  final String listingTitle;
  final String listingId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _bg = Color(0xFFF5F5F5);
  static const Color _lightGreenFill = Color(0xFFF0F7F0);
  static const Color _border = Color(0xFFE5E7EB);

  final ChatService _chatService = ChatService();
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  Map<String, dynamic>? _otherUserData;
  ListingModel? _listing;
  bool _isSending = false;

  String get _otherUserName =>
      (_otherUserData?['fullName'] as String?) ??
      (_otherUserData?['username'] as String?) ??
      'User';

  @override
  void initState() {
    super.initState();
    _loadOtherUser();
    _loadListing();
    _markAsRead();
  }

  Future<void> _markAsRead() async {
    try {
      await FirebaseFirestore.instance
          .collection('conversations')
          .doc(widget.conversationId)
          .update({'isRead': true});
    } catch (e) {
      debugPrint('Error marking conversation read: $e');
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadOtherUser() async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(widget.otherUserId)
              .get();
      if (!mounted) return;
      setState(() => _otherUserData = doc.data());
    } catch (e) {
      debugPrint('Error loading other user: $e');
    }
  }

  Future<void> _loadListing() async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> doc =
          await FirebaseFirestore.instance
              .collection('listings')
              .doc(widget.listingId)
              .get();
      final Map<String, dynamic>? data = doc.data();
      if (data == null) return;
      if (!mounted) return;
      setState(() {
        _listing = ListingModel(
          id: doc.id,
          title: (data['title'] as String?) ?? widget.listingTitle,
          description: (data['description'] as String?) ?? '',
          price: (data['price'] ?? 0).toDouble(),
          category: (data['category'] as String?) ?? '',
          listingType: (data['listingType'] as String?) ?? 'sell',
          locationTag: (data['locationTag'] as String?) ?? '',
          imageUrl: (data['imageUrl'] as String?) ?? '',
          sellerId: (data['sellerId'] as String?) ?? widget.otherUserId,
          createdAt:
              (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      });
    } catch (e) {
      debugPrint('Error loading listing: $e');
    }
  }

  Future<void> _sendMessage() async {
    final String text = _textController.text.trim();
    if (text.isEmpty || _isSending) return;
    setState(() => _isSending = true);
    _textController.clear();
    try {
      await _chatService.sendMessage(
        conversationId: widget.conversationId,
        text: text,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
  }

  void _openListing() {
    if (_listing == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(listing: _listing!),
      ),
    );
  }

  String _formatTime(DateTime t) {
    final String h = t.hour.toString().padLeft(2, '0');
    final String m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final String myUid = FirebaseAuth.instance.currentUser?.uid ?? '';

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
        title: Text(
          _otherUserName,
          style: const TextStyle(
            color: _darkGreen,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildListingRefCard(),
            Expanded(child: _buildMessagesList(myUid)),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildListingRefCard() {
    return GestureDetector(
      onTap: _openListing,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: _lightGreenFill,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_offer_outlined,
                color: _darkGreen, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Re:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _darkGreen,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.listingTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _darkText,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: _darkGreen, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMessagesList(String myUid) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _chatService.getMessages(widget.conversationId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: _darkGreen),
          );
        }

        final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
            snapshot.data?.docs ?? const [];

        if (docs.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Send a message to start the conversation.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _gray, fontSize: 13),
              ),
            ),
          );
        }

        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final Map<String, dynamic> data = docs[index].data();
            final String senderId = (data['senderId'] as String?) ?? '';
            final String text = (data['text'] as String?) ?? '';
            final DateTime time =
                (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();
            final bool isMe = senderId == myUid;

            final String? prevSender = index == 0
                ? null
                : (docs[index - 1].data()['senderId'] as String?);
            final bool showName = prevSender != senderId;

            return _MessageBubble(
              text: text,
              time: _formatTime(time),
              isMe: isMe,
              showName: showName,
              senderName: isMe ? 'You' : _otherUserName,
            );
          },
        );
      },
    );
  }

  Widget _buildInputBar() {
    return Container(
      decoration: const BoxDecoration(
        color: _white,
        border: Border(top: BorderSide(color: _border)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 42, maxHeight: 120),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: _bg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: _border),
              ),
              child: TextField(
                controller: _textController,
                minLines: 1,
                maxLines: 5,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(color: _gray, fontSize: 14),
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
                style: const TextStyle(fontSize: 14, color: _darkText),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: _darkGreen,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _isSending ? null : _sendMessage,
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Icon(Icons.send, color: _white, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.text,
    required this.time,
    required this.isMe,
    required this.showName,
    required this.senderName,
  });

  final String text;
  final String time;
  final bool isMe;
  final bool showName;
  final String senderName;

  static const Color _darkGreen = Color(0xFF1A5C2A);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _darkText = Color(0xFF1B2B22);
  static const Color _bubbleGray = Color(0xFFEFEFEF);

  @override
  Widget build(BuildContext context) {
    final Alignment alignment =
        isMe ? Alignment.centerRight : Alignment.centerLeft;
    final CrossAxisAlignment crossAxis =
        isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final Color bubbleColor = isMe ? _darkGreen : _bubbleGray;
    final Color textColor = isMe ? _white : _darkText;
    final BorderRadius radius = BorderRadius.only(
      topLeft: const Radius.circular(14),
      topRight: const Radius.circular(14),
      bottomLeft: Radius.circular(isMe ? 14 : 4),
      bottomRight: Radius.circular(isMe ? 4 : 14),
    );

    return Padding(
      padding: EdgeInsets.only(top: showName ? 10 : 4),
      child: Align(
        alignment: alignment,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          child: Column(
            crossAxisAlignment: crossAxis,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showName)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      isMe ? 0 : 6, 0, isMe ? 6 : 0, 4),
                  child: Text(
                    senderName,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _gray,
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: radius,
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 14,
                    color: textColor,
                    height: 1.3,
                  ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.only(left: 4, right: 4, top: 3),
                child: Text(
                  time,
                  style: const TextStyle(fontSize: 10, color: _gray),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
