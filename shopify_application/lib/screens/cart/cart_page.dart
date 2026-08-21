import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shopify_application/models/auth_provider.dart' as auth;
import 'package:shopify_application/models/cart_provider.dart';
import 'package:shopify_application/screens/checkout/checkout_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<auth.AuthProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final cart = cartProvider.items;

    if (authProvider.user == null) {
      return _buildLoginRequired(context);
    }

    const double shippingCost = 9.99;
    final double subtotal = cartProvider.totalPrice;
    final double total = subtotal + (cart.isEmpty ? 0 : shippingCost);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 800;

    return cart.isEmpty
        ? _buildEmptyCart(context)
        : isDesktop
            ? _buildDesktopLayout(context, cart, cartProvider, authProvider,
                shippingCost, subtotal, total)
            : _buildMobileLayout(context, cart, cartProvider, authProvider,
                shippingCost, subtotal, total);
  }

  // ── Desktop Layout ─────────────────────────────────────────
  Widget _buildDesktopLayout(
    BuildContext context,
    List cart,
    CartProvider cartProvider,
    auth.AuthProvider authProvider,
    double shippingCost,
    double subtotal,
    double total,
  ) {
    return Row(
      children: [
        // Items list
        Expanded(
          flex: 3,
          child: _buildItemsList(context, cart, cartProvider, authProvider),
        ),
        // Summary panel
        Expanded(
          flex: 2,
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF0D1F14),
              border: Border(
                left: BorderSide(color: Color(0xFF1e3526), width: 1),
              ),
            ),
            child: _buildSummaryPanel(
                context, shippingCost, subtotal, total, cartProvider, authProvider),
          ),
        ),
      ],
    );
  }

  // ── Mobile Layout ──────────────────────────────────────────
  Widget _buildMobileLayout(
    BuildContext context,
    List cart,
    CartProvider cartProvider,
    auth.AuthProvider authProvider,
    double shippingCost,
    double subtotal,
    double total,
  ) {
    return Column(
      children: [
        Expanded(
          child: _buildItemsList(context, cart, cartProvider, authProvider),
        ),
        _buildSummaryPanel(
            context, shippingCost, subtotal, total, cartProvider, authProvider),
      ],
    );
  }

  // ── Items List ─────────────────────────────────────────────
  Widget _buildItemsList(BuildContext context, List cart,
      CartProvider cartProvider, auth.AuthProvider authProvider) {
    final uid = authProvider.user!.uid;

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: cart.length,
      itemBuilder: (context, index) {
        final item = cart[index];
        return Dismissible(
          key: Key('${item.product.id}_$index'),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFe23636).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: const Color(0xFFe23636).withValues(alpha: 0.3)),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.delete_outline_rounded,
                    color: Color(0xFFe23636), size: 28),
                const SizedBox(height: 4),
                Text(
                  'Remove',
                  style: GoogleFonts.splineSans(
                    color: const Color(0xFFe23636),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          onDismissed: (_) =>
              cartProvider.removeFromCart(item.product, uid),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF142218),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF1e3526), width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Product image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      item.product.img,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(
                        width: 80,
                        height: 80,
                        color: const Color(0xFF1e3526),
                        child: const Icon(Icons.image_not_supported,
                            color: Colors.white38),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.splineSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.product.price,
                          style: GoogleFonts.splineSans(
                            color: const Color(0xFF36e27b),
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Quantity controls
                        Row(
                          children: [
                            _qtyButton(
                              icon: Icons.remove,
                              onTap: () =>
                                  cartProvider.decreaseQuantity(index, uid),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Padding(
                                key: ValueKey(item.quantity),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16),
                                child: Text(
                                  '${item.quantity}',
                                  style: GoogleFonts.splineSans(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            _qtyButton(
                              icon: Icons.add,
                              onTap: () =>
                                  cartProvider.increaseQuantity(index, uid),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Price + delete
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\$${item.totalPrice.toStringAsFixed(2)}',
                        style: GoogleFonts.splineSans(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => cartProvider.removeFromCart(
                            item.product, uid),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFFe23636).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.delete_outline_rounded,
                              color: Color(0xFFe23636), size: 18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Summary Panel ──────────────────────────────────────────
  Widget _buildSummaryPanel(
    BuildContext context,
    double shippingCost,
    double subtotal,
    double total,
    CartProvider cartProvider,
    auth.AuthProvider authProvider,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF0D1F14),
        boxShadow: [
          BoxShadow(
              color: Colors.black54, blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Free shipping promo
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF36e27b).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: const Color(0xFF36e27b).withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.local_shipping_outlined,
                    color: const Color(0xFF36e27b).withValues(alpha: 0.7),
                    size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    subtotal >= 200
                        ? 'You qualify for free shipping!'
                        : 'Add \$${(200 - subtotal).toStringAsFixed(2)} more for free shipping',
                    style: GoogleFonts.splineSans(
                      color: const Color(0xFF7aad8e),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _summaryRow('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
          const SizedBox(height: 10),
          _summaryRow(
            'Shipping',
            subtotal >= 200 ? 'FREE' : '\$${shippingCost.toStringAsFixed(2)}',
            valueColor: subtotal >= 200 ? const Color(0xFF36e27b) : null,
          ),
          const SizedBox(height: 14),
          Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  Colors.transparent,
                  const Color(0xFF1e3526),
                  Colors.transparent,
                ]),
              )),
          const SizedBox(height: 14),
          _summaryRow(
            'Total',
            '\$${(subtotal >= 200 ? subtotal : total).toStringAsFixed(2)}',
            isBold: true,
            valueColor: const Color(0xFF36e27b),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                final finalTotal = subtotal >= 200 ? subtotal : total;
                final shipping = subtotal >= 200 ? 0.0 : shippingCost;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CheckoutPage(
                      subtotal: subtotal,
                      shipping: shipping,
                      total: finalTotal,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF36e27b),
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline_rounded, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Checkout',
                    style: GoogleFonts.splineSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Login Required ─────────────────────────────────────────
  Widget _buildLoginRequired(BuildContext context) {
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
                  color: const Color(0xFF36e27b).withValues(alpha: 0.15)),
            ),
            child: Icon(
              Icons.lock_outline_rounded,
              size: 56,
              color: const Color(0xFF7aad8e).withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Login Required',
            style: GoogleFonts.splineSans(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please login to view your cart',
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: 200,
            height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF36e27b),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                'Go to Login',
                style: GoogleFonts.splineSans(
                    fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty Cart ─────────────────────────────────────────────
  Widget _buildEmptyCart(BuildContext context) {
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
                  color: const Color(0xFF36e27b).withValues(alpha: 0.15)),
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              size: 56,
              color: const Color(0xFF36e27b).withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Your cart is empty',
            style: GoogleFonts.splineSans(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add items to get started!',
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: 200,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: Text(
                'Continue Shopping',
                style: GoogleFonts.splineSans(
                    fontWeight: FontWeight.bold, fontSize: 14),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF36e27b),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────
  Widget _qtyButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFF1e3526),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: const Color(0xFF36e27b).withValues(alpha: 0.15), width: 0.5),
        ),
        child: Icon(icon, color: const Color(0xFF7aad8e), size: 16),
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.splineSans(
            color: isBold ? Colors.white : const Color(0xFF7aad8e),
            fontSize: isBold ? 17 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.splineSans(
            color: valueColor ?? (isBold ? Colors.white : Colors.white70),
            fontSize: isBold ? 20 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
