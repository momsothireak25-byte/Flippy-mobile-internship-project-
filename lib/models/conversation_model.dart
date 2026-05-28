class ConversationModel {
  final String id;
  final String buyerId;
  final String sellerId;
  final String listingId;
  final String listingTitle;
  final String lastMessage;
  final DateTime lastMessageTime;
  final List<String> participants;
  final bool isRead;

  const ConversationModel({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.listingId,
    required this.listingTitle,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.participants,
    required this.isRead,
  });
}
