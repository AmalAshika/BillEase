class Product {
  String id;
  String name;
  double price;
  int quantity;
  String category;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "price": price,
      "quantity": quantity,
      "category": category,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map["id"] ?? "",
      name: map["name"] ?? "",
      price: (map["price"] as num?)?.toDouble() ?? 0.0,
      quantity: (map["quantity"] as num?)?.toInt() ?? 0,
      category: map["category"] ?? "",
    );
  }

  Product copyWith({
    String? id,
    String? name,
    double? price,
    int? quantity,
    String? category,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
    );
  }
}