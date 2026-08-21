import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shopify_application/models/auth_provider.dart' as auth;
import 'package:shopify_application/models/cart_provider.dart';
import 'package:shopify_application/models/cart_model.dart';
import 'package:shopify_application/screens/order/order_page.dart';

class CheckoutPage extends StatefulWidget {
  final double subtotal;
  final double shipping;
  final double total;

  const CheckoutPage({
    super.key,
    required this.subtotal,
    required this.shipping,
    required this.total,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _zipController = TextEditingController();

  String _selectedPayment = 'Credit Card';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'label': 'Credit Card',
      'icon': Icons.credit_card,
      'detail': 'Visa / Mastercard'
    },
    {
      'label': 'Bank Transfer',
      'icon': Icons.account_balance,
      'detail': 'Direct bank transfer'
    },
    {
      'label': 'E-Wallet',
      'icon': Icons.account_balance_wallet,
      'detail': 'GoPay / OVO / Dana'
    },
    {
      'label': 'Cash on Delivery',
      'icon': Icons.money,
      'detail': 'Pay when delivered'
    },
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Simulate order processing
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    final uid =
        Provider.of<auth.AuthProvider>(context, listen: false).user!.uid;
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final cartItems = List<CartItem>.from(cartProvider.items);
    await cartProvider.clearCart(uid);

    setState(() => _isLoading = false);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrderPage(
          total: widget.total,
          paymentMethod: _selectedPayment,
          address: '${_addressController.text}, ${_cityController.text}',
          items: cartItems,
          subtotal: widget.subtotal,
          shipping: widget.shipping,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF122118),
      appBar: AppBar(
        backgroundColor: const Color(0xFF122118),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Checkout',
          style: GoogleFonts.splineSans(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── SHIPPING ADDRESS ──────────────────────────────────────
            _sectionTitle('📦 Shipping Address'),
            const SizedBox(height: 12),
            _buildField(
              controller: _nameController,
              label: 'Full Name',
              icon: Icons.person_outline,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _phoneController,
              label: 'Phone Number',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Phone is required' : null,
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _addressController,
              label: 'Street Address',
              icon: Icons.location_on_outlined,
              maxLines: 2,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Address is required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildField(
                    controller: _cityController,
                    label: 'City',
                    icon: Icons.location_city_outlined,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'City required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildField(
                    controller: _zipController,
                    label: 'ZIP',
                    icon: Icons.pin_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'ZIP required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // ── PAYMENT METHOD ───────────────────────────────────────
            _sectionTitle('💳 Payment Method'),
            const SizedBox(height: 12),
            ...(_paymentMethods.map((method) {
              final isSelected = _selectedPayment == method['label'];
              return GestureDetector(
                onTap: () =>
                    setState(() => _selectedPayment = method['label']),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF36e27b).withValues(alpha: 0.12)
                        : const Color(0xFF1b2e23),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF36e27b)
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF36e27b).withValues(alpha: 0.2)
                              : const Color(0xFF254632),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          method['icon'] as IconData,
                          color: isSelected
                              ? const Color(0xFF36e27b)
                              : Colors.white70,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              method['label'],
                              style: GoogleFonts.splineSans(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              method['detail'],
                              style: GoogleFonts.splineSans(
                                color: const Color(0xFF95c6a9),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Icon(Icons.check_circle,
                            color: Color(0xFF36e27b), size: 22),
                    ],
                  ),
                ),
              );
            })),
            const SizedBox(height: 28),

            // ── ORDER SUMMARY ────────────────────────────────────────
            _sectionTitle('🧾 Order Summary'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1b2e23),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _summaryRow('Subtotal',
                      '\$${widget.subtotal.toStringAsFixed(2)}'),
                  const SizedBox(height: 8),
                  _summaryRow('Shipping',
                      '\$${widget.shipping.toStringAsFixed(2)}'),
                  const Divider(color: Colors.white12, height: 20),
                  _summaryRow(
                    'Total',
                    '\$${widget.total.toStringAsFixed(2)}',
                    isBold: true,
                    valueColor: const Color(0xFF36e27b),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── PLACE ORDER BUTTON ────────────────────────────────────
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _placeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF36e27b),
                  foregroundColor: Colors.black,
                  disabledBackgroundColor:
                      const Color(0xFF36e27b).withValues(alpha: 0.6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.black),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_outline, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Place Order — \$${widget.total.toStringAsFixed(2)}',
                            style: GoogleFonts.splineSans(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.splineSans(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: keyboardType,
      maxLines: maxLines,
      cursorColor: const Color(0xFF36e27b),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF95c6a9)),
        prefixIcon: Icon(icon, color: const Color(0xFF95c6a9), size: 20),
        filled: true,
        fillColor: const Color(0xFF1b2e23),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Color(0xFF36e27b), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red.shade400, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red.shade400, width: 1.5),
        ),
        errorStyle: const TextStyle(color: Colors.redAccent),
      ),
      validator: validator,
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
            color: isBold ? Colors.white : Colors.white70,
            fontSize: isBold ? 15 : 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.splineSans(
            color: valueColor ?? (isBold ? Colors.white : Colors.white70),
            fontSize: isBold ? 17 : 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
