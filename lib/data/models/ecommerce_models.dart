class Category {
  final String id;
  final String name;
  final String icon;
  final String type;

  Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.type,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      icon: json['icon'] ?? '',
      type: json['type'] ?? 'NORMAL',
    );
  }
}

class Product {
  final String id;
  final String name;
  final String description;
  final String story;
  final String brand;
  final double price;
  final String categoryId;
  final String gender;
  final List<String> images;
  final List<ProductFeature> features;
  final List<ProductVariant> variants;
  final int totalStock;
  final double avgRating;
  final int reviewCount;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.story,
    required this.brand,
    required this.price,
    required this.categoryId,
    required this.gender,
    required this.images,
    required this.features,
    required this.variants,
    required this.totalStock,
    this.avgRating = 0.0,
    this.reviewCount = 0,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      story: json['story'] ?? '',
      brand: json['brand'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      categoryId: (json['categoryId'] is Map) ? json['categoryId']['_id'] : (json['categoryId'] ?? ''),
      gender: json['gender'] ?? 'UNISEX',
      images: List<String>.from(json['images'] ?? []),
      features: (json['features'] as List? ?? [])
          .map((e) => ProductFeature.fromJson(e))
          .toList(),
      variants: (json['variants'] as List? ?? [])
          .map((e) => ProductVariant.fromJson(e))
          .toList(),
      totalStock: json['totalStock'] ?? 0,
      avgRating: (json['avgRating'] ?? 0).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
    );
  }
}

class ProductFeature {
  final String icon;
  final String label;

  ProductFeature({required this.icon, required this.label});

  factory ProductFeature.fromJson(Map<String, dynamic> json) {
    return ProductFeature(
      icon: json['icon'] ?? '',
      label: json['label'] ?? '',
    );
  }
}

class ProductVariant {
  final String type;
  final String name;
  final String value;
  final int stock;
  final double price;

  ProductVariant({
    required this.type,
    required this.name,
    required this.value,
    required this.stock,
    required this.price,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      type: json['type'] ?? '',
      name: json['name'] ?? '',
      value: json['value'] ?? '',
      stock: json['stock'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
    );
  }
}

class Order {
  final String id;
  final String readableOrderId;
  final String orderStatus;
  final String paymentStatus;
  final double totalAmount;
  final double subtotal;
  final double tax;
  final double shippingFee;
  final List<OrderItemSnapshot> orderItems;
  final DateTime createdAt;
  final OrderAddress? address;
  final String? refundReason;

  Order({
    required this.id,
    required this.readableOrderId,
    required this.orderStatus,
    required this.paymentStatus,
    required this.totalAmount,
    required this.subtotal,
    required this.tax,
    required this.shippingFee,
    required this.orderItems,
    required this.createdAt,
    this.address,
    this.refundReason,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['_id'] ?? '',
      readableOrderId: json['orderId'] ?? '',
      orderStatus: json['orderStatus'] ?? '',
      paymentStatus: json['paymentStatus'] ?? '',
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      tax: (json['tax'] ?? 0).toDouble(),
      shippingFee: (json['shippingFee'] ?? 0).toDouble(),
      orderItems: (json['orderItems'] as List? ?? [])
          .map((e) => OrderItemSnapshot.fromJson(e))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      address: json['address'] != null ? OrderAddress.fromJson(json['address']) : null,
      refundReason: json['refundReason'],
    );
  }
}

class OrderAddress {
  final String street;
  final String city;
  final String state;
  final String pincode;

  OrderAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.pincode,
  });

  factory OrderAddress.fromJson(Map<String, dynamic> json) {
    return OrderAddress(
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
    );
  }

  String get fullAddress => "$street, $city, $state - $pincode";
}

class OrderItemSnapshot {
  final String productId;
  final String nameSnapshot;
  final double priceSnapshot;
  final int quantity;

  OrderItemSnapshot({
    required this.productId,
    required this.nameSnapshot,
    required this.priceSnapshot,
    required this.quantity,
  });

  factory OrderItemSnapshot.fromJson(Map<String, dynamic> json) {
    return OrderItemSnapshot(
      productId: (json['productId'] is Map) ? json['productId']['_id'] : (json['productId'] ?? ''),
      nameSnapshot: json['nameSnapshot'] ?? '',
      priceSnapshot: (json['priceSnapshot'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 0,
    );
  }
}

class Review {
  final String id;
  final double rating;
  final String comment;
  final String buyerName;
  final String? buyerAvatar;
  final int helpfulCount;

  Review({
    required this.id,
    required this.rating,
    required this.comment,
    required this.buyerName,
    this.buyerAvatar,
    required this.helpfulCount,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['_id'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      comment: json['comment'] ?? '',
      buyerName: json['buyerId'] != null ? json['buyerId']['name'] ?? 'Anonymous' : 'Anonymous',
      buyerAvatar: json['buyerId'] != null ? json['buyerId']['avatar'] : null,
      helpfulCount: json['helpfulCount'] ?? 0,
    );
  }
}

// ─── E-Receipt Models ───────────────────────────────────────────────────────

class EReceiptAddress {
  final String street;
  final String city;
  final String pincode;

  EReceiptAddress({required this.street, required this.city, required this.pincode});

  factory EReceiptAddress.fromJson(Map<String, dynamic> json) => EReceiptAddress(
        street: json['street'] ?? '',
        city: json['city'] ?? '',
        pincode: json['pincode'] ?? '',
      );

  String get fullAddress => '$street, $city – $pincode';
}

class EReceiptBuyer {
  final String name;
  final String email;
  final EReceiptAddress address;

  EReceiptBuyer({required this.name, required this.email, required this.address});

  factory EReceiptBuyer.fromJson(Map<String, dynamic> json) => EReceiptBuyer(
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        address: EReceiptAddress.fromJson(json['address'] ?? {}),
      );
}

class EReceiptItem {
  final String name;
  final int quantity;
  final double price;
  final double total;

  EReceiptItem({required this.name, required this.quantity, required this.price, required this.total});

  factory EReceiptItem.fromJson(Map<String, dynamic> json) => EReceiptItem(
        name: json['name'] ?? '',
        quantity: json['quantity'] ?? 1,
        price: (json['price'] ?? 0).toDouble(),
        total: (json['total'] ?? 0).toDouble(),
      );
}

class EReceiptSummary {
  final double subtotal;
  final double shipping;
  final double tax;
  final double total;

  EReceiptSummary({required this.subtotal, required this.shipping, required this.tax, required this.total});

  factory EReceiptSummary.fromJson(Map<String, dynamic> json) => EReceiptSummary(
        subtotal: (json['subtotal'] ?? 0).toDouble(),
        shipping: (json['shipping'] ?? 0).toDouble(),
        tax: (json['tax'] ?? 0).toDouble(),
        total: (json['total'] ?? 0).toDouble(),
      );
}

class EReceiptPayment {
  final String status;
  final String method;
  final String orderId;

  EReceiptPayment({required this.status, required this.method, required this.orderId});

  factory EReceiptPayment.fromJson(Map<String, dynamic> json) => EReceiptPayment(
        status: json['status'] ?? '',
        method: json['method'] ?? 'Razorpay',
        orderId: json['orderId'] ?? '',
      );
}

class EReceipt {
  final String receiptId;
  final String orderNumber;
  final DateTime date;
  final EReceiptBuyer buyer;
  final List<EReceiptItem> items;
  final EReceiptSummary summary;
  final EReceiptPayment payment;

  EReceipt({
    required this.receiptId,
    required this.orderNumber,
    required this.date,
    required this.buyer,
    required this.items,
    required this.summary,
    required this.payment,
  });

  factory EReceipt.fromJson(Map<String, dynamic> json) => EReceipt(
        receiptId: json['receiptId'] ?? '',
        orderNumber: json['orderNumber'] ?? '',
        date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
        buyer: EReceiptBuyer.fromJson(json['buyer'] ?? {}),
        items: (json['items'] as List? ?? []).map((e) => EReceiptItem.fromJson(e)).toList(),
        summary: EReceiptSummary.fromJson(json['summary'] ?? {}),
        payment: EReceiptPayment.fromJson(json['payment'] ?? {}),
      );
}

class ProductReview {
  final String id;
  final int rating;
  final String comment;
  final String buyerName;
  final String? buyerAvatar;
  final DateTime createdAt;

  ProductReview({
    required this.id,
    required this.rating,
    required this.comment,
    required this.buyerName,
    this.buyerAvatar,
    required this.createdAt,
  });

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    return ProductReview(
      id: json['id'] ?? json['_id'] ?? '',
      rating: json['rating'] ?? 5,
      comment: json['comment'] ?? '',
      buyerName: json['buyer']?['name'] ?? 'Anonymous',
      buyerAvatar: json['buyer']?['avatar'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
