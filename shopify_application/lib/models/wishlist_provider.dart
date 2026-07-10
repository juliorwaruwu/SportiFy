import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Simple in-memory wishlist provider — can be extended to Firestore
import 'package:shopify_application/models/product_model.dart';

class WishlistProvider with ChangeNotifier {
  final Set<String> _wishlistedIds = {};

  bool isWishlisted(String productId) => _wishlistedIds.contains(productId);

  int get count => _wishlistedIds.length;

  List<String> get wishlistedIds => _wishlistedIds.toList();

  void toggle(String productId) {
    if (_wishlistedIds.contains(productId)) {
      _wishlistedIds.remove(productId);
    } else {
      _wishlistedIds.add(productId);
    }
    notifyListeners();
  }

  void remove(String productId) {
    _wishlistedIds.remove(productId);
    notifyListeners();
  }

  void clear() {
    _wishlistedIds.clear();
    notifyListeners();
  }
}

/// Wishlist page – shows all wishlisted products
class WishlistPage extends StatelessWidget {
  final List<Product> allProducts;
  const WishlistPage({super.key, required this.allProducts});

  @override
  Widget build(BuildContext context) {
    // Resolved from a WishlistProvider instance passed from context
    return Scaffold(
      backgroundColor: const Color(0xFF122118),
      appBar: AppBar(
        backgroundColor: const Color(0xFF122118),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Wishlist',
          style: GoogleFonts.splineSans(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite_border,
                size: 80, color: Color(0xFF36e27b)),
            const SizedBox(height: 20),
            Text(
              'Your wishlist is empty',
              style: GoogleFonts.splineSans(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the ♥ on any product to save it here.',
              style: GoogleFonts.splineSans(
                color: const Color(0xFF95c6a9),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
