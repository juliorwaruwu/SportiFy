import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shopify_application/models/cart_provider.dart';
import 'package:shopify_application/models/wishlist_provider.dart';
import 'package:shopify_application/screens/cart/cart_page.dart';
import 'package:shopify_application/screens/history/history_page.dart';
import 'package:shopify_application/screens/home/product_detail_page.dart';
import 'package:shopify_application/screens/profile/profile_page.dart';
import 'package:shopify_application/models/product_model.dart';
import 'package:shopify_application/screens/wishlist/wishlist_page.dart';

class SportyApp extends StatefulWidget {
  const SportyApp({super.key});

  @override
  State<SportyApp> createState() => _SportyAppState();
}

class _SportyAppState extends State<SportyApp> {
  int _selectedIndex = 0;
  final ScrollController _scrollController = ScrollController();
  final PageController _bannerController = PageController();
  Timer? _bannerTimer;
  String _selectedCategory = 'All';
  String _searchQuery = '';

  final List<Product> products = [
    Product(
      id: '1',
      title: 'Sporty Bag',
      price: '\$145.99',
      img: 'assets/images/bag.jpg',
      description:
          'Premium sport bag with multiple compartments, water-resistant material, and ergonomic shoulder straps.',
      category: 'Accessories',
      rating: 4.7,
    ),
    Product(
      id: '2',
      title: 'Sporty Volleyball Shoes',
      price: '\$250.99',
      img: 'assets/images/shoes1.jpg',
      description:
          'High-performance volleyball shoes with excellent grip and ankle support. Lightweight and breathable.',
      category: 'Sepatu',
      rating: 4.8,
    ),
    Product(
      id: '3',
      title: 'Volleyball Jersey',
      price: '\$89.99',
      img: 'assets/images/jersey1.jpg',
      description:
          'Breathable volleyball jersey made from moisture-wicking fabric with number customization.',
      category: 'Baju/Jersey',
      rating: 4.5,
    ),
    Product(
      id: '4',
      title: 'Basketball Jersey',
      price: '\$90.99',
      img: 'assets/images/basketjersey1.jpg',
      description:
          'Professional basketball jersey with mesh fabric for optimal ventilation.',
      category: 'Baju/Jersey',
      rating: 4.6,
    ),
    Product(
      id: '5',
      title: 'Sports Headband',
      price: '\$40.45',
      img: 'assets/images/headband.jpg',
      description:
          'Comfortable non-slip headband that keeps sweat out of your eyes during intense workouts.',
      category: 'Accessories',
      rating: 4.3,
    ),
    Product(
      id: '6',
      title: 'Basketball Shoes',
      price: '\$269.99',
      img: 'assets/images/pumabasketballshoes.jpg',
      description:
          'Premium PUMA basketball shoes with superior cushioning and lateral support.',
      category: 'Sepatu',
      rating: 4.9,
    ),
  ];

  final List<String> categories = const [
    'All',
    'Baju/Jersey',
    'Sepatu',
    'Accessories',
  ];

  final List<Map<String, String>> banners = const [
    {
      'img': 'assets/images/trending1.jpg',
      'title': 'New Season',
      'subtitle': 'Running Collection',
    },
    {
      'img': 'assets/images/trending2.jpg',
      'title': 'Basketball',
      'subtitle': 'Pro Gear 2026',
    },
    {
      'img': 'assets/images/trending3.jpg',
      'title': 'Training',
      'subtitle': 'Performance Wear',
    },
    {
      'img': 'assets/images/trending4.jpg',
      'title': 'Volleyball',
      'subtitle': 'Championship Series',
    },
  ];

  List<Product> get displayedProducts {
    List<Product> base = _selectedCategory == 'All'
        ? products
        : products.where((p) => p.category == _selectedCategory).toList();
    if (_searchQuery.isEmpty) return base;
    return base
        .where((p) => p.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _startBannerTimer();
  }

  void _startBannerTimer() {
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_bannerController.hasClients) return;
      final nextPage = (_bannerController.page?.round() ?? 0) + 1;
      _bannerController.animateToPage(
        nextPage % banners.length,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _scrollController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 800;

    final List<Widget> pages = [
      _buildHomePage(isDesktop),
      const WishlistPage(),
      const CartPage(),
      const HistoryPage(),
      const ProfilePage(),
    ];

    final appBarTitles = ['Sportify', 'Wishlist', 'Cart', 'History', 'Profile'];

    return Scaffold(
      backgroundColor: const Color(0xFF0a1a10),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0a1a10),
        elevation: 0,
        centerTitle: false,
        title: Text(
          appBarTitles[_selectedIndex],
          style: GoogleFonts.bebasNeue(
            fontSize: 26,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ),
        actions: _selectedIndex == 0
            ? [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      onPressed: () => setState(() => _selectedIndex = 1),
                      icon: const Icon(Icons.favorite_border,
                          color: Colors.white, size: 24),
                    ),
                    if (Provider.of<WishlistProvider>(context).count > 0)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${Provider.of<WishlistProvider>(context).count}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      onPressed: () => setState(() => _selectedIndex = 2),
                      icon: const Icon(Icons.shopping_bag_outlined,
                          color: Colors.white, size: 26),
                    ),
                    if (cart.itemCount > 0)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: Color(0xFF36e27b),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              cart.itemCount > 9 ? '9+' : '${cart.itemCount}',
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ]
            : [],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: _buildBottomNav(cart),
    );
  }

  // ── Bottom Navigation ──────────────────────────────────────
  Widget _buildBottomNav(CartProvider cart) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0D1F14),
        boxShadow: [
          BoxShadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, -2)),
        ],
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF36e27b),
        unselectedItemColor: const Color(0xFF5a8c6e),
        selectedLabelStyle: GoogleFonts.splineSans(fontWeight: FontWeight.bold, fontSize: 10),
        unselectedLabelStyle: GoogleFonts.splineSans(fontSize: 10),
        onTap: _onItemTapped,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Wishlist',
          ),
          BottomNavigationBarItem(
            icon: _cartNavIcon(cart, false),
            activeIcon: _cartNavIcon(cart, true),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'History',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _cartNavIcon(CartProvider cart, bool active) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(active ? Icons.shopping_bag : Icons.shopping_bag_outlined),
        if (cart.itemCount > 0)
          Positioned(
            top: -4,
            right: -6,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: Color(0xFF36e27b),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  cart.itemCount > 9 ? '9+' : '${cart.itemCount}',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ── Home Page Content ──────────────────────────────────────
  Widget _buildHomePage(bool isDesktop) {
    final cart = Provider.of<CartProvider>(context);
    final wishlist = Provider.of<WishlistProvider>(context);

    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.zero,
      children: [
        _buildHeroBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: _buildSearchBar(),
        ),
        _buildCategoryChips(),
        _buildSectionHeader(),
        if (displayedProducts.isEmpty)
          _buildEmptySearch()
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: displayedProducts.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isDesktop ? 3 : 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 3 / 4.8,
              ),
              itemBuilder: (context, index) {
                return _buildProductCard(displayedProducts[index], cart, wishlist);
              },
            ),
          ),
      ],
    );
  }

  // ── Hero Banner with auto-slide ────────────────────────────
  Widget _buildHeroBanner() {
    return SizedBox(
      height: 200,
      child: Stack(
        children: [
          PageView.builder(
            controller: _bannerController,
            itemCount: banners.length,
            itemBuilder: (context, index) {
              final banner = banners[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    banner['img']!,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(color: const Color(0xFF1b2e23)),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [Colors.transparent, Color(0xCC000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    bottom: 28,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF36e27b),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'NEW',
                            style: GoogleFonts.splineSans(
                              color: Colors.black,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          banner['title']!,
                          style: GoogleFonts.bebasNeue(
                            color: Colors.white,
                            fontSize: 28,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          banner['subtitle']!,
                          style: GoogleFonts.splineSans(
                            color: const Color(0xFF36e27b),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            bottom: 8,
            right: 16,
            child: Row(
              children: List.generate(
                banners.length,
                (i) => AnimatedBuilder(
                  animation: _bannerController,
                  builder: (context, child) {
                    double page = 0;
                    if (_bannerController.hasClients && _bannerController.page != null) {
                      page = _bannerController.page!;
                    }
                    final isActive = i.toDouble() == page.roundToDouble();
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(left: 4),
                      width: isActive ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isActive ? const Color(0xFF36e27b) : Colors.white38,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Search Bar ─────────────────────────────────────────────
  Widget _buildSearchBar() {
    return TextField(
      onChanged: (v) => setState(() => _searchQuery = v),
      style: GoogleFonts.splineSans(color: Colors.white, fontSize: 14),
      cursorColor: const Color(0xFF36e27b),
      decoration: InputDecoration(
        hintText: 'Search products...',
        hintStyle: GoogleFonts.splineSans(color: const Color(0xFF4a7a5e)),
        prefixIcon: const Icon(Icons.search, color: Color(0xFF4a7a5e), size: 22),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, color: Color(0xFF7aad8e), size: 20),
                onPressed: () => setState(() => _searchQuery = ''),
              )
            : null,
        filled: true,
        fillColor: const Color(0xFF142218),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF1e3526), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF1e3526), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF36e27b), width: 1.5),
        ),
      ),
    );
  }

  // ── Category Chips ─────────────────────────────────────────
  Widget _buildCategoryChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: SizedBox(
        height: 40,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          itemBuilder: (context, i) {
            final cat = categories[i];
            final active = cat == _selectedCategory;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: active ? const Color(0xFF36e27b) : const Color(0xFF142218),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: active
                        ? const Color(0xFF36e27b)
                        : const Color(0xFF1e3526),
                    width: 1,
                  ),
                ),
                child: Text(
                  cat,
                  style: GoogleFonts.splineSans(
                    color: active ? Colors.black : const Color(0xFF7aad8e),
                    fontWeight: active ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── Section Header ─────────────────────────────────────────
  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _searchQuery.isNotEmpty
                ? 'Search Results'
                : _selectedCategory == 'All'
                    ? 'All Products'
                    : _selectedCategory,
            style: GoogleFonts.splineSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF142218),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF1e3526), width: 0.5),
            ),
            child: Text(
              '${displayedProducts.length} items',
              style: GoogleFonts.splineSans(
                fontSize: 12,
                color: const Color(0xFF36e27b),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty Search ───────────────────────────────────────────
  Widget _buildEmptySearch() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.search_off,
              size: 64, color: const Color(0xFF7aad8e).withValues(alpha: 0.4)),
          const SizedBox(height: 16),
          Text(
            'No products found',
            style: GoogleFonts.splineSans(
              color: const Color(0xFF7aad8e),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // ── Product Card ───────────────────────────────────────────
  Widget _buildProductCard(
      Product product, CartProvider cart, WishlistProvider wishlist) {
    final isWishlisted = wishlist.isWishlisted(product.id);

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
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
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
                    // Top bar
                    Positioned(
                      top: 8,
                      left: 8,
                      right: 8,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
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
                          GestureDetector(
                            onTap: () {
                              wishlist.toggle(product.id);
                              ScaffoldMessenger.of(context).clearSnackBars();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isWishlisted
                                        ? 'Removed from wishlist'
                                        : '${product.title} saved!',
                                  ),
                                  duration: const Duration(seconds: 1),
                                  backgroundColor: isWishlisted
                                      ? const Color(0xFF1b2e23)
                                      : const Color(0xFF145a2e),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                ),
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: isWishlisted
                                    ? const Color(0xFFe23636).withValues(alpha: 0.9)
                                    : Colors.black.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isWishlisted
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.white,
                                size: 15,
                              ),
                            ),
                          ),
                        ],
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        product.price,
                        style: GoogleFonts.splineSans(
                          color: const Color(0xFF36e27b),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ProductDetailPage(product: product)),
                        ),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: Color(0xFF36e27b),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add, color: Colors.black, size: 16),
                        ),
                      ),
                    ],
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
