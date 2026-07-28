// QYENOS — Marketplace Domain: FarmerReview Entity
// Loop 268: Buyer ratings and reviews for farmer reputation model.

class FarmerReview {
  const FarmerReview({
    required this.reviewId,
    required this.farmerUid,
    required this.buyerUid,
    required this.buyerName,
    required this.rating,
    required this.comment,
    this.transactionReference,
    this.isVerifiedTransaction = false,
    required this.createdAt,
  });

  final String reviewId;
  final String farmerUid;
  final String buyerUid;
  final String buyerName;
  final double rating;
  final String comment;
  final String? transactionReference;
  final bool isVerifiedTransaction;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'farmerUid': farmerUid,
      'buyerUid': buyerUid,
      'buyerName': buyerName,
      'rating': rating,
      'comment': comment,
      'transactionReference': transactionReference,
      'isVerifiedTransaction': isVerifiedTransaction,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FarmerReview.fromMap(Map<String, dynamic> map, String id) {
    return FarmerReview(
      reviewId: id,
      farmerUid: map['farmerUid'] as String? ?? '',
      buyerUid: map['buyerUid'] as String? ?? '',
      buyerName: map['buyerName'] as String? ?? 'Verified Buyer',
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
      comment: map['comment'] as String? ?? '',
      transactionReference: map['transactionReference'] as String?,
      isVerifiedTransaction: map['isVerifiedTransaction'] as bool? ?? false,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
