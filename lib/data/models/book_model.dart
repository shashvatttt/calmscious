class BookModel {
  final String? id;
  final String title;
  final String? description;
  final String? author;
  final double softcopyPrice;
  final double hardcopyPrice;
  final String? thumbnail;
  final int stock;
  final bool isActive;
  final String? createdBy;

  BookModel({
    this.id,
    required this.title,
    this.description,
    this.author,
    this.softcopyPrice = 0,
    this.hardcopyPrice = 0,
    this.thumbnail,
    this.stock = 0,
    this.isActive = true,
    this.createdBy,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['_id'],
      title: json['title'] ?? '',
      description: json['description'],
      author: json['author'],
      softcopyPrice: double.tryParse(json['softcopyPrice']?.toString() ?? json['adminPrice']?.toString() ?? json['price']?.toString() ?? '0') ?? 0,
      hardcopyPrice: double.tryParse(json['hardcopyPrice']?.toString() ?? json['marketPrice']?.toString() ?? json['price']?.toString() ?? '0') ?? 0,
      thumbnail: json['thumbnail'],
      stock: json['stock'] ?? 0,
      isActive: json['isActive'] ?? true,
      createdBy: json['createdBy'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'author': author,
      'softcopyPrice': softcopyPrice,
      'hardcopyPrice': hardcopyPrice,
      'thumbnail': thumbnail,
      'stock': stock,
      'isActive': isActive,
      'createdBy': createdBy,
    };
  }
}
