import 'product_model.dart';

class Order {
  final String id;
  final String userId;
  final List<Product> products;
  final DateTime orderDate;
  final double totalPrice;
  final String status; // contoh: 'pending', 'completed', 'cancelled'

  Order({
    required this.id,
    required this.userId,
    required this.products,
    required this.orderDate,
    required this.totalPrice,
    required this.status,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    var productsJson = json['products'] as List? ?? [];
    return Order(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      products: productsJson.map((p) => Product.fromJson(p)).toList(),
      orderDate: DateTime.tryParse(json['orderDate'] ?? '') ?? DateTime.now(),
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'products': products.map((p) => p.toJson()).toList(),
      'orderDate': orderDate.toIso8601String(),
      'totalPrice': totalPrice,
      'status': status,
    };
  }
}
