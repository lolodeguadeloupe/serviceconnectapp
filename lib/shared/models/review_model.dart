class ReviewModel {
  final String id;
  final String bookingId;
  final String serviceId;
  final String clientId;
  final String providerId;
  final double rating;
  final String? comment;
  final List<String> imageUrls;
  final DateTime createdAt;
  final bool isVerified;

  ReviewModel({
    required this.id,
    required this.bookingId,
    required this.serviceId,
    required this.clientId,
    required this.providerId,
    required this.rating,
    this.comment,
    this.imageUrls = const [],
    required this.createdAt,
    this.isVerified = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookingId': bookingId,
      'serviceId': serviceId,
      'clientId': clientId,
      'providerId': providerId,
      'rating': rating,
      'comment': comment,
      'imageUrls': imageUrls,
      'createdAt': createdAt.toIso8601String(),
      'isVerified': isVerified,
    };
  }

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      bookingId: json['bookingId'],
      serviceId: json['serviceId'],
      clientId: json['clientId'],
      providerId: json['providerId'],
      rating: json['rating'].toDouble(),
      comment: json['comment'],
      imageUrls: List<String>.from(json['imageUrls'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      isVerified: json['isVerified'] ?? false,
    );
  }
}