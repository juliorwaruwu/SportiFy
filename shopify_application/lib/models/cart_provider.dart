import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shopify_application/models/product_model.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  Map<String, dynamic> toJson() {
    return {
      "id": product.id,
      "title": product.title,
      "price": product.price,
      "img": product.img,
      "quantity": quantity,
    };
  }
}

class CartProvider with ChangeNotifier {
  List<CartItem> items = [];

  double get totalPrice {
    return items.fold(
        0, (sum, item) => sum + (double.parse(item.product.price) * item.quantity));
  }

  // 🟢 Tambah ke cart
  Future<void> addToCart(Product product, String uid) async {
    final index = items.indexWhere((i) => i.product.id == product.id);

    if (index >= 0) {
      items[index].quantity++;
    } else {
      items.add(CartItem(product: product));
    }

    notifyListeners();
    _saveCartToFirestore(uid);
  }

  // 🔵 Tambah quantity
  void increaseQuantity(int index, String uid) {
    items[index].quantity++;
    notifyListeners();
    _saveCartToFirestore(uid);
  }

  // 🔵 Kurangi quantity
  void decreaseQuantity(int index, String uid) {
    if (items[index].quantity > 1) {
      items[index].quantity--;
    } else {
      items.removeAt(index);
    }
    notifyListeners();
    _saveCartToFirestore(uid);
  }

  // 🔴 Hapus item
  void removeFromCart(Product product, String uid) {
    items.removeWhere((i) => i.product.id == product.id);
    notifyListeners();
    _saveCartToFirestore(uid);
  }

  // 🟣 Simpan cart ke Firestore
  Future<void> _saveCartToFirestore(String uid) async {
    await FirebaseFirestore.instance
        .collection("carts")
        .doc(uid)
        .set({
      "items": items.map((e) => e.toJson()).toList(),
    });
  }

  // 🟡 Listen realtime cart dari Firestore
  void listenCart(String uid) {
    FirebaseFirestore.instance
        .collection("carts")
        .doc(uid)
        .snapshots()
        .listen((snap) {
      if (!snap.exists) return;

      List data = snap.data()?["items"] ?? [];

      items = data.map((item) {
        return CartItem(
          product: Product(
            id: item["id"],
            title: item["title"],
            price: item["price"],
            img: item["img"],
          ),
          quantity: item["quantity"],
        );
      }).toList();

      notifyListeners();
    });
  }
}
