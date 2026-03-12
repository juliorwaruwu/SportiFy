import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shopify_application/screens/cart/cart_page.dart';
import 'package:shopify_application/screens/home/product_detail_page.dart';
import 'package:shopify_application/models/product_model.dart';

class SportyApp extends StatefulWidget {
  const SportyApp({super.key});

  @override
  State<SportyApp> createState() => _SportyAppState();
}

class _SportyAppState extends State<SportyApp> {
  int _selectedIndex = 0;
  final ScrollController _scrollController = ScrollController();

  // 📦 Product list
  final List<Product> products = [
    Product(
      id: '1',
      title: "Sporty Bag",
      price: "\$145.99",
      img: "assets/images/bag.jpg",
    ),
    Product(
      id: '2',
      title: "Sporty Volleyball shoes",
      price: "\$250.99",
      img: "assets/images/shoes1.jpg",
    ),
    Product(
      id: '3',
      title: "Volleyball Jersey",
      price: "\$89.99",
      img: "assets/images/jersey1.jpg",
    ),
    Product(
      id: '4',
      title: "Basketball Jersey ",
      price: "\$90.99",
      img: "assets/images/basketjersey1.jpg",
    ),
    Product(
      id: '5',
      title: "Headband",
      price: "\$40.45",
      img: "assets/images/Headband.jpg",
    ),
    Product(
      id: '6',
      title: "Basketball Shoes",
      price: "\$269.99",
      img: "assets/images/pumabasketballshoes.jpg",
    ),
  ];

  // 📂 Category list
  final List<Map<String, String>> categories = const [
    {"title": "Baju/Jersey Olahraga"},
    {"title": "Celana"},
    {"title": "Sepatu"},
    {"title": "Sandal"},
    {"title": "Kaos Kaki"},
    {"title": "Alat Olahraga"},
  ];

  // 📈 Trending images
  final List<String> trending = const [
    "assets/images/trending1.jpg",
    "assets/images/trending2.jpg",
    "assets/images/trending3.jpg",
    "assets/images/trending4.jpg",
  ];

  List<Product> filteredProducts = [];

  @override
  void initState() {
    super.initState();
    filteredProducts = products; // awalnya semua produk tampil
  }

  // 🔍 fungsi search
  void _searchProducts(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredProducts = products;
      } else {
        filteredProducts = products
            .where((product) =>
                product.title.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });

    // otomatis scroll ke hasil pertama
    if (filteredProducts.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          400, // posisi scroll (bisa kamu atur sesuai tampilanmu)
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  // 🛒 Go to Cart
  void _goToCart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartPage()),
    );
  }

  // 🔄 Bottom navigation handler
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // 📄 Pages (Home, Cart, Profile)
  late final List<Widget> _pages = [
    _buildHomePage(),
    const CartPage(),
    _buildProfilePage(),
  ];

  // 🏠 HOME PAGE
  Widget _buildHomePage() {
    return ListView(
      controller: _scrollController,
      children: [
        // 🔍 Search bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: _searchProducts, // real-time search
            style: const TextStyle(color: Colors.white),
            cursorColor: const Color(0xFF36e27b),
            decoration: InputDecoration(
              hintText: "Search products...",
              hintStyle: const TextStyle(color: Color(0xFF95c6a9)),
              prefixIcon: const Icon(Icons.search, color: Color(0xFF95c6a9)),
              filled: true,
              fillColor: const Color(0xFF254632),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        // 🧩 Categories
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1b3224),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      categories[index]["title"]!,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 20),

        // 🔥 Trending Now
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            "Trending Now",
            style: GoogleFonts.splineSans(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: trending.length,
            itemBuilder: (context, index) {
              final titles = ["Running", "Basketball", "Training", "Volley"];
              return Container(
                width: 140,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1b3224),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                      child: Image.asset(
                        trending[index],
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        titles[index],
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 20),

        // 🛍 Products Grid
        Padding(
          padding: const EdgeInsets.all(12),
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: filteredProducts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 3 / 4,
            ),
            itemBuilder: (context, index) {
              final product = filteredProducts[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailPage(product: product),
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          product.img,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.title,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    Text(
                      product.price,
                      style: const TextStyle(
                        color: Color(0xFF95c6a9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // 👤 Profile page (sementara dummy)
  Widget _buildProfilePage() {
    return const Center(
      child: Text(
        "Profile Page (Coming Soon)",
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  // 🧭 MAIN BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF122118),
      appBar: AppBar(
        backgroundColor: const Color(0xFF122118),
        elevation: 0,
        centerTitle: true,
        title: Text(
          ["Sporty", "Explore", "Profile"][_selectedIndex],
          style: GoogleFonts.splineSans(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: _selectedIndex == 0
            ? [
                IconButton(
                  onPressed: _goToCart,
                  icon: const Icon(Icons.shopping_cart_outlined,
                      color: Colors.white),
                ),
              ]
            : [],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF1b3224),
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.white,
        unselectedItemColor: const Color(0xFF95c6a9),
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart), label: "Cart"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
