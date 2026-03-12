// import 'dart:io';
// import 'package:flutter/material.dart';
// import '../models/product_model.dart';
// import '../services/firestore_cart_service.dart';
// import '../services/storage_service.dart';

// class ProductProvider with ChangeNotifier {
//   final FirestoreService _firestore = FirestoreService();
//   final StorageService _storage = StorageService();

//   List<Product> products = [];

//   // Listen real-time
//   void listenProducts() {
//     _firestore.getProductsStream().listen((list) {
//       products = list;
//       notifyListeners();
//     });
//   }

//   // CREATE
//   Future<void> addProduct({
//     required String title,
//     required String price,
//     required File imageFile,
//   }) async {
//     final imageUrl = await _storage.uploadProductImage(imageFile);

//     final product = Product(
//       id: '', // Firestore akan generate id sendiri
//       title: title,
//       price: price,
//       img: imageUrl,
//     );

//     await _firestore.createProduct(product);
//   }

//   // UPDATE
//   Future<void> updateProduct({
//     required Product product,
//     File? newImageFile,
//   }) async {
//     String imageUrl = product.img;

//     if (newImageFile != null) {
//       await _storage.deleteImage(product.img);
//       imageUrl = await _storage.uploadProductImage(newImageFile);
//     }

//     final updated = Product(
//       id: product.id,
//       title: product.title,
//       price: product.price,
//       img: imageUrl,
//     );

//     await _firestore.updateProduct(updated);
//   }

//   // DELETE
//   Future<void> deleteProduct(Product product) async {
//     if (product.img.isNotEmpty) {
//       await _storage.deleteImage(product.img);
//     }

//     await _firestore.deleteProduct(product.id);
//   }
// }
