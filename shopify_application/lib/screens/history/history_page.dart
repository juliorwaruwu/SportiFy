import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shopify_application/models/history_provider.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final history = Provider.of<HistoryProvider>(context);
    final orders = history.orders;

    if (orders.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return _buildOrderCard(context, order);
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
              Icons.receipt_long_outlined,
              size: 56,
              color: const Color(0xFF36e27b).withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No orders yet',
            style: GoogleFonts.splineSans(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your purchase history will appear here',
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderHistory order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF142218),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1e3526), width: 1),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: order.statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _orderIcon(order.status),
              color: order.statusColor,
              size: 22,
            ),
          ),
          title: Text(
            order.orderId,
            style: GoogleFonts.splineSans(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: order.statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  order.statusLabel,
                  style: GoogleFonts.splineSans(
                    color: order.statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatDate(order.date),
                style: GoogleFonts.splineSans(
                  color: const Color(0xFF7aad8e),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          trailing: Text(
            '\$${order.total.toStringAsFixed(2)}',
            style: GoogleFonts.splineSans(
              color: const Color(0xFF36e27b),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          children: [
            // Items list
            ...order.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          item.product.img,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 44,
                            height: 44,
                            color: const Color(0xFF1e3526),
                            child: const Icon(Icons.image, color: Colors.white38, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.product.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.splineSans(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Qty: ${item.quantity}  ·  \$${item.totalPrice.toStringAsFixed(2)}',
                              style: GoogleFonts.splineSans(
                                color: const Color(0xFF7aad8e),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
            // Summary
            const Divider(color: Color(0xFF1e3526), height: 16),
            _summaryRow('Subtotal', '\$${order.subtotal.toStringAsFixed(2)}'),
            const SizedBox(height: 4),
            _summaryRow('Shipping', '\$${order.shipping.toStringAsFixed(2)}'),
            const SizedBox(height: 4),
            _summaryRow('Payment', order.paymentMethod),
            const SizedBox(height: 4),
            _summaryRow('Address', order.address, maxLines: 2),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {int maxLines = 1}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.splineSans(color: const Color(0xFF7aad8e), fontSize: 12),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: GoogleFonts.splineSans(color: Colors.white70, fontSize: 12),
          ),
        ),
      ],
    );
  }

  IconData _orderIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.processing:
        return Icons.autorenew_rounded;
      case OrderStatus.shipped:
        return Icons.local_shipping_outlined;
      case OrderStatus.delivered:
        return Icons.check_circle_outline;
      case OrderStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
