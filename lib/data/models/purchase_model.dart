class PurchaseModel {
  final String? id;
  final String userId;
  final dynamic bookId; // Can be string or Map/BookModel depending on API
  final String type; // SOFTCOPY | HARDCOPY
  final String status; // PENDING | COMPLETED
  final String? paymentId;
  final bool hasSoftcopyAccess;
  final String deliveryStatus; // NOT_SHIPPED | SHIPPED | DELIVERED
  final Map<String, dynamic>? deliveryAddress;

  PurchaseModel({
    this.id,
    required this.userId,
    required this.bookId,
    required this.type,
    required this.status,
    this.paymentId,
    this.hasSoftcopyAccess = false,
    this.deliveryStatus = 'NOT_SHIPPED',
    this.deliveryAddress,
  });

  factory PurchaseModel.fromJson(Map<String, dynamic> json) {
    return PurchaseModel(
      id: json['_id'],
      userId: json['userId'] ?? '',
      bookId: json['bookId'],
      type: json['type'] ?? '',
      status: json['status'] ?? 'PENDING',
      paymentId: json['paymentId'],
      hasSoftcopyAccess: json['hasSoftcopyAccess'] ?? false,
      deliveryStatus: json['deliveryStatus'] ?? 'NOT_SHIPPED',
      deliveryAddress: json['deliveryAddress'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'bookId': bookId,
      'type': type,
      'status': status,
      'paymentId': paymentId,
      'hasSoftcopyAccess': hasSoftcopyAccess,
      'deliveryStatus': deliveryStatus,
      'deliveryAddress': deliveryAddress,
    };
  }
}
