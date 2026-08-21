import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shopify_application/models/wishlist_provider.dart';
import 'package:shopify_application/models/product_model.dart';
import 'package:shopify_application/screens/home/product_detail_page.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  // Hardcoded product list (mirrors home_page.dart)
  static final List<Product> _allProducts = [
    Product(
      id: '1', title: 'Sporty Bag', price: '\$145.99',
      img: 'assets/images/bag.jpg',
      description: 'Premium sport bag with multiple compartments.',
      category: 'Accessories', rating: 4.7,
    ),
    Product(
      id: '2', title: 'Sporty Volleyball Shoes', price: '\$250.99',
      img: 'assets/images/shoes1.jpg',
      description: 'High-performance volleyball shoes with excellent grip.',
      category: 'Sepatu', rating: 4.8,
    ),
    Product(
      id: '3', title: 'Volleyball Jersey', price: '\$89.99',
      img: 'assets/images/jersey1.jpg',
      description: 'Breathable volleyball jersey made from moisture-wicking fabric.',
      category: 'Baju/Jersey', rating: 4.5,
    ),
    Product(
      id: '4', title: 'Basketball Jersey', price: '\$90.99',
      img: 'assets/images/basketjersey1.jpg',
      description: 'Professional basketball jersey with mesh fabric.',
      category: 'Baju/Jersey', rating: 4.6,
    ),
    Product(
      id: '5', title: 'Sports Headband', price: '\$40.45',
      img: 'assets/images/headband.jpg',
      description: 'Comfortable non-slip headband for intense workouts.',
      category: 'Accessories', rating: 4.3,
    ),
    Product(
      id: '6', title: 'Basketball Shoes', price: '\$269.99',
      img: 'assets/images/pumabasketballshoes.jpg',
      description: 'Premium PUMA basketball shoes with superior cushioning.',
      category: 'Sepatu', rating: 4.9,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final wishlist = Provider.of<WishlistProvider>(context);
    final wishlistedProducts = _allProducts
        .where((p) => wishlist.isWishlisted(p.id))
        .toList();

    if (wishlistedProducts.isEmpty) {
      return _buildEmptyState();
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 3 / 4.8,
      ),
      itemCount: wishlistedProducts.length,
      itemBuilder: (context, index) {
        final product = wishlistedProducts[index];
        return _buildWishlistCard(context, product, wishlist);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFF142218),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: const Color(0xFF36e27b).withValues(alpha: 0.15),
              ),
            ),
            child: Icon(
              Icons.favorite_border,
              size: 56,
              color: const Color(0xFF36e27b).withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Your wishlist is empty',
            style: GoogleFonts.splineSans(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the heart on any product to save it here',
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWishlistCard(
      BuildContext context, Product product, WishlistProvider wishlist) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailPage(product: product)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF142218),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1e3526), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      product.img,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(
                        color: const Color(0xFF1e3526),
                        child: const Icon(Icons.image_not_supported,
                            color: Colors.white38, size: 40),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () {
                          wishlist.toggle(product.id);
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${product.title} removed'),
                              duration: const Duration(seconds: 1),
                              backgroundColor: const Color(0xFF1b2e23),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFFe23636).withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.favorite,
                              color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star,
                                color: Color(0xFFFFD700), size: 11),
                            const SizedBox(width: 2),
                            Text(
                              product.rating.toString(),
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.splineSans(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.price,
                    style: GoogleFonts.splineSans(
                      color: const Color(0xFF36e27b),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
