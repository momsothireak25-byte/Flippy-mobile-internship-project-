import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> getOrCreateConversation({
    required String sellerId,
    required String listingId,
    required String listingTitle,
    required double listingPrice,
    required String listingType,
  }) async {
    final String buyerId = _auth.currentUser!.uid;

    final QuerySnapshot<Map<String, dynamic>> existing = await _firestore
        .collection('conversations')
        .where('participants', arrayContains: buyerId)
        .get();

    final List<QueryDocumentSnapshot<Map<String, dynamic>>> match =
        existing.docs.where((doc) {
      final Map<String, dynamic> data = doc.data();
      final List<String> participants =
          List<String>.from(data['participants'] ?? const []);
      return participants.contains(sellerId);
    }).toList();

    final String price = listingType == 'sell'
        ? '\$${listingPrice.toStringAsFixed(0)}'
        : listingType == 'swap'
            ? 'Trade'
            : 'Free';

    if (match.isNotEmpty) {
      await sendMessage(
        conversationId: match.first.id,
        text:
            '👋 Hi! I\'m also interested in your listing: "$listingTitle" ($price)',
      );
      return match.first.id;
    }

    final DocumentReference<Map<String, dynamic>> doc =
        await _firestore.collection('conversations').add({
      'buyerId': buyerId,
      'sellerId': sellerId,
      'listingId': listingId,
      'listingTitle': listingTitle,
      'lastMessage': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'participants': [buyerId, sellerId],
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await sendMessage(
      conversationId: doc.id,
      text: '👋 Hi! I\'m interested in your listing: "$listingTitle" ($price)',
    );

    return doc.id;
  }

  Future<void> sendMessage({
    required String conversationId,
    required String text,
  }) async {
    final String senderId = _auth.currentUser!.uid;
    final WriteBatch batch = _firestore.batch();

    final DocumentReference<Map<String, dynamic>> messageRef = _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .doc();

    batch.set(messageRef, {
      'senderId': senderId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    final DocumentReference<Map<String, dynamic>> convRef =
        _firestore.collection('conversations').doc(conversationId);

    batch.update(convRef, {
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
      'isRead': false,
      'lastSenderId': senderId,
    });

    await batch.commit();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(
      String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getConversations() {
    final String uid = _auth.currentUser!.uid;
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots();
  }

  Stream<int> getUnreadCount() {
    final String? uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(0);
    return _firestore
        .collection('conversations')
        .where('participants', arrayContains: uid)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs.where((doc) {
              final Map<String, dynamic> data = doc.data();
              return data['lastSenderId'] != uid;
            }).length);
  }
}
