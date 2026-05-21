class ListingModel {
  const ListingModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.listingType,
    required this.locationTag,
    required this.imageUrl,
    required this.sellerId,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final double price;
  final String category;
  final String listingType;
  final String locationTag;
  final String imageUrl;
  final String sellerId;
  final DateTime createdAt;
}
