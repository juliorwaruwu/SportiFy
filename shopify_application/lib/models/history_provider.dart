import 'package:flutter/material.dart';
import 'package:shopify_application/models/cart_model.dart';

enum OrderStatus { processing, shipped, delivered, cancelled }

class OrderHistory {
  final String orderId;
  final DateTime date;
  final List<CartItem> items;
  final double subtotal;
  final double shipping;
  final double total;
  final String paymentMethod;
  final String address;
  OrderStatus status;

  OrderHistory({
    required this.orderId,
    required this.date,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.total,
    required this.paymentMethod,
    required this.address,
    this.status = OrderStatus.processing,
  });

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  String get statusLabel {
    switch (status) {
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get statusColor {
    switch (status) {
      case OrderStatus.processing:
        return const Color(0xFFe6a23c);
      case OrderStatus.shipped:
        return const Color(0xFF36e27b);
      case OrderStatus.delivered:
        return const Color(0xFF36e27b);
      case OrderStatus.cancelled:
        return const Color(0xFFe23636);
    }
  }
}

class HistoryProvider with ChangeNotifier {
  final List<OrderHistory> _orders = [];

  List<OrderHistory> get orders => List.unmodifiable(_orders);

  int get orderCount => _orders.length;

  double get totalSpent => _orders.fold(0.0, (sum, o) => sum + o.total);

  void addOrder(OrderHistory order) {
    _orders.insert(0, order);
    notifyListeners();
  }

  void updateStatus(String orderId, OrderStatus newStatus) {
    final index = _orders.indexWhere((o) => o.orderId == orderId);
    if (index != -1) {
      _orders[index].status = newStatus;
      notifyListeners();
    }
  }
}
