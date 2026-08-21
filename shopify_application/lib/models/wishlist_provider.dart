import 'package:flutter/material.dart';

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
