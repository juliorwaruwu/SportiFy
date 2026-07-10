// lib/models/cart_model.dart
import 'product_model.dart';

class CartItem {
  String? id; // Firestore document id (optional)
  final Product product;
  int quantity;

  CartItem({
    this.id,
    required this.product,
    this.quantity = 1,
  });

  /// Total price for this cart item (quantity × unit price)
  double get totalPrice => product.priceValue * quantity;

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json, {String? id}) {
    return CartItem(
      id: id,
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      quantity: (json['quantity'] ?? 1) as int,
    );
  }
}

class Cart {
  final List<CartItem> items;

  Cart({List<CartItem>? items}) : items = items ?? [];

  double get totalPrice => items.fold(0, (sum, item) => sum + item.totalPrice);

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  void addProduct(Product product) {
    final index = items.indexWhere((i) => i.product.id == product.id);
    if (index != -1) {
      items[index].quantity++;
    } else {
      items.add(CartItem(product: product));
    }
  }

  void removeProduct(Product product) {
    final index = items.indexWhere((i) => i.product.id == product.id);
    if (index != -1) {
      if (items[index].quantity > 1) {
        items[index].quantity--;
      } else {
        items.removeAt(index);
      }
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  factory Cart.fromJson(Map<String, dynamic> json) {
    var itemsJson = json['items'] as List? ?? [];
    return Cart(
      items: itemsJson.map((item) => CartItem.fromJson(item)).toList(),
    );
  }
}
