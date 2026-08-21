import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shopify_application/models/cart_model.dart';
import 'package:shopify_application/models/history_provider.dart';

class OrderPage extends StatefulWidget {
  final double total;
  final String paymentMethod;
  final String address;
  final List<CartItem> items;
  final double subtotal;
  final double shipping;

  const OrderPage({
    super.key,
    required this.total,
    required this.paymentMethod,
    required this.address,
    this.items = const [],
    this.subtotal = 0,
    this.shipping = 0,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  final String _orderId =
      'SPT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.4, 1.0, curve: Curves.easeIn)),
    );
    _controller.forward();

    // Save to history
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _saveToHistory();
    });
  }

  void _saveToHistory() {
    final historyProvider =
        Provider.of<HistoryProvider>(context, listen: false);
    historyProvider.addOrder(OrderHistory(
      orderId: _orderId,
      date: DateTime.now(),
      items: widget.items,
      subtotal: widget.subtotal,
      shipping: widget.shipping,
      total: widget.total,
      paymentMethod: widget.paymentMethod,
      address: widget.address,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0a1a10),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF36e27b).withValues(alpha: 0.15),
                    border: Border.all(
                      color: const Color(0xFF36e27b),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            const Color(0xFF36e27b).withValues(alpha: 0.3),
                        blurRadius: 40,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 64,
                    color: Color(0xFF36e27b),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    Text(
                      'Order Confirmed!',
                      style: GoogleFonts.bebasNeue(
                        fontSize: 36,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your order has been placed successfully.\nWe\'ll send you a notification when it ships.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.splineSans(
                        color: const Color(0xFF7aad8e),
                        fontSize: 14,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              FadeTransition(
                opacity: _fadeAnim,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF142218),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: const Color(0xFF1e3526), width: 1),
                  ),
                  child: Column(
                    children: [
                      _detailRow(
                          label: 'Order ID',
                          value: _orderId,
                          valueBold: true),
                      const Divider(color: Color(0xFF1e3526), height: 20),
                      _detailRow(
                        label: 'Total Paid',
                        value: '\$${widget.total.toStringAsFixed(2)}',
                        valueColor: const Color(0xFF36e27b),
                        valueBold: true,
                      ),
                      const SizedBox(height: 8),
                      _detailRow(
                          label: 'Payment',
                          value: widget.paymentMethod),
                      const SizedBox(height: 8),
                      _detailRow(
                          label: 'Ship to',
                          value: widget.address,
                          maxLines: 2),
                      const SizedBox(height: 8),
                      _detailRow(
                          label: 'Est. Delivery',
                          value: '3–5 business days'),
                      const SizedBox(height: 8),
                      _detailRow(
                          label: 'Items',
                          value: '${widget.items.length} products'),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            '/home',
                            (route) => false,
                          );
                        },
                        icon: const Icon(Icons.home_outlined),
                        label: Text(
                          'Continue Shopping',
                          style: GoogleFonts.splineSans(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF36e27b),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            '/home',
                            (route) => false,
                          );
                          // After navigation, switch to history tab
                          // User can tap history tab manually
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                  'Check the History tab to view your order'),
                              backgroundColor: const Color(0xFF142218),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(
                                    color: Color(0xFF36e27b), width: 0.5),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.receipt_long_outlined,
                            size: 18),
                        label: Text(
                          'View Order History',
                          style: GoogleFonts.splineSans(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF36e27b),
                          side: const BorderSide(
                              color: Color(0xFF36e27b), width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow({
    required String label,
    required String value,
    bool valueBold = false,
    Color? valueColor,
    int maxLines = 1,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: GoogleFonts.splineSans(
              color: valueColor ?? Colors.white,
              fontSize: 13,
              fontWeight: valueBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}
