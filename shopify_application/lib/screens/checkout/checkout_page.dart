import 'package:flutter/material.dart';
import 'package:shopify_application/screens/order/order_page.dart';



class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  void _placeOrder(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const OrderPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF122118),
      appBar: AppBar(
        backgroundColor: const Color(0xFF122118),
        title: const Text("Checkout", style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text("Confirm your order details:",
                style: TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 16),
            const ListTile(
              leading: Icon(Icons.location_on, color: Colors.white),
              title: Text("Jl. Sudirman No. 45, Jakarta", style: TextStyle(color: Colors.white)),
            ),
            const ListTile(
              leading: Icon(Icons.credit_card, color: Colors.white),
              title: Text("Visa •••• 1234", style: TextStyle(color: Colors.white)),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () => _placeOrder(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF36e27b),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.all(16),
              ),
              child: const Text("Place Order"),
            ),
          ],
        ),
      ),
    );
  }
}
