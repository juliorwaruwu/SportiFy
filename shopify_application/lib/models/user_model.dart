class UserModel {
  final String id;
  final String name;
  final String email;
  final String? profileImage; // opsional
  final List<String>? orderIds; // list order id user ini

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    this.orderIds,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      profileImage: json['profileImage'],
      orderIds: (json['orderIds'] as List?)?.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profileImage': profileImage,
      'orderIds': orderIds,
    };
  }
}
