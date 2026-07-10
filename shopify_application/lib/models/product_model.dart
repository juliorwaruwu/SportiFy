class Product {
  final String id;
  final String title;
  final String price;
  final String img;
  final String description;
  final String category;
  final double rating;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.img,
    this.description =
        'High-quality sporty apparel perfect for your next workout or match! Designed for comfort, performance, and durability.',
    this.category = 'General',
    this.rating = 4.5,
  });

  /// Parse price string (e.g. "$145.99") to double
  double get priceValue {
    final clean = price.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(clean) ?? 0.0;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      price: json['price'] ?? '',
      img: json['img'] ?? '',
      description: json['description'] ??
          'High-quality sporty apparel perfect for your next workout or match!',
      category: json['category'] ?? 'General',
      rating: (json['rating'] ?? 4.5).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'img': img,
      'description': description,
      'category': category,
      'rating': rating,
    };
  }
}
