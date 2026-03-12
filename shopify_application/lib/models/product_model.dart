class Product {
  final String id;
  final String title;
  final String price;
  final String img;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.img,
  });

  // Factory untuk buat objek dari JSON / Firebase
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      price: json['price'] ?? '',
      img: json['image'] ?? '',
    );
  }

  // Convert ke JSON (untuk upload ke Firebase / simpan ke lokal)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'image': img,
    };
  }
}
