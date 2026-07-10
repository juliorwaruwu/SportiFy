import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shopify_application/models/cart_model.dart';
import 'package:shopify_application/models/product_model.dart';

class CartProvider with ChangeNotifier {
  List<CartItem> _items = [];

  List<CartItem> get items => _items;

  int get itemCount => _items.fold(0, (acc, item) => acc + item.quantity);

  double get totalPrice =>
      _items.fold(0.0, (acc, item) => acc + item.totalPrice);

  // 🟢 Add to cart (or increment quantity if already exists)
  Future<void> addToCart(Product product, String uid) async {
    final index = _items.indexWhere((i) => i.product.id == product.id);

    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }

    notifyListeners();
    await _saveCartToFirestore(uid);
  }

  // 🔵 Increase quantity
  Future<void> increaseQuantity(int index, String uid) async {
    _items[index].quantity++;
    notifyListeners();
    await _saveCartToFirestore(uid);
  }

  // 🔵 Decrease quantity (remove if hits 0)
  Future<void> decreaseQuantity(int index, String uid) async {
    if (_items[index].quantity > 1) {
      _items[index].quantity--;
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
    await _saveCartToFirestore(uid);
  }

  // 🔴 Remove item entirely
  Future<void> removeFromCart(Product product, String uid) async {
    _items.removeWhere((i) => i.product.id == product.id);
    notifyListeners();
    await _saveCartToFirestore(uid);
  }

  // 🗑 Clear entire cart
  Future<void> clearCart(String uid) async {
    _items = [];
    notifyListeners();
    await _saveCartToFirestore(uid);
  }

  // 🗑 Clear locally (on logout, no Firestore write)
  void clearLocalCart() {
    _items = [];
    notifyListeners();
  }

  // 🟣 Save cart to Firestore
  Future<void> _saveCartToFirestore(String uid) async {
    try {
      await FirebaseFirestore.instance.collection('carts').doc(uid).set({
        'items': _items.map((e) => e.toJson()).toList(),
      });
    } catch (e) {
      debugPrint('Error saving cart: $e');
    }
  }

  // 🟡 Listen to real-time cart from Firestore
  void listenCart(String uid) {
    FirebaseFirestore.instance
        .collection('carts')
        .doc(uid)
        .snapshots()
        .listen((snap) {
      if (!snap.exists) {
        _items = [];
        notifyListeners();
        return;
      }

      final List data = snap.data()?['items'] ?? [];

      _items = data.map((item) {
        return CartItem.fromJson(item as Map<String, dynamic>);
      }).toList();

      notifyListeners();
    });
  }
}
