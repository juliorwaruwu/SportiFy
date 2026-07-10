// lib/services/firestore_cart_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_model.dart';
import '../models/product_model.dart';

class FirestoreCartService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _cartCol(String uid) =>
      _db.collection('users').doc(uid).collection('cart');

  /// Stream semua cart item untuk user (real-time)
  Stream<List<CartItem>> streamCartItems(String uid) {
    return _cartCol(uid).snapshots().map((snap) {
      return snap.docs.map((doc) {
        return CartItem.fromJson(doc.data(), id: doc.id);
      }).toList();
    });
  }

  /// Tambah produk ke cart: kalau product sudah ada -> increment qty, kalau tidak -> add new doc
  Future<void> addOrIncrementProduct(String uid, Product product) async {
    final col = _cartCol(uid);
    final existing = await col.where('product.id', isEqualTo: product.id).limit(1).get();

    if (existing.docs.isNotEmpty) {
      final doc = existing.docs.first;
      await doc.reference.update({'quantity': FieldValue.increment(1)});
    } else {
      await col.add({
        'product': product.toJson(),
        'quantity': 1,
      });
    }
  }

  /// Set quantity langsung (jika qty <= 0 -> hapus doc)
  Future<void> setQuantity(String uid, String cartDocId, int qty) async {
    final docRef = _cartCol(uid).doc(cartDocId);
    if (qty <= 0) {
      await docRef.delete();
    } else {
      await docRef.update({'quantity': qty});
    }
  }

  /// Increase dengan FieldValue.increment
  Future<void> increaseQuantity(String uid, String cartDocId) async {
    await _cartCol(uid).doc(cartDocId).update({'quantity': FieldValue.increment(1)});
  }

  /// Decrease, dan jika setelah decrease jadi 0 maka hapus
  Future<void> decreaseQuantity(String uid, String cartDocId) async {
    final docRef = _cartCol(uid).doc(cartDocId);
    final doc = await docRef.get();
    if (!doc.exists) return;

    final currentQty = (doc.data()?['quantity'] ?? 1) as int;
    if (currentQty <= 1) {
      await docRef.delete();
    } else {
      await docRef.update({'quantity': FieldValue.increment(-1)});
    }
  }

  /// Remove item langsung
  Future<void> removeItem(String uid, String cartDocId) async {
    await _cartCol(uid).doc(cartDocId).delete();
  }

  /// Optional: clear all cart for user
  Future<void> clearCart(String uid) async {
    final snap = await _cartCol(uid).get();
    final batch = _db.batch();
    for (var d in snap.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }
}
