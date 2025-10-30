class User {
  String fullName;
  String email;
  String phone;
  String? image;
  String? provider;
  String? id;

  User({
    required this.fullName,
    required this.email,
    required this.phone,
    this.image,
    this.provider,
    this.id,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      fullName: json['fullName'],
      email: json['email'],
      phone: json['phone'],
      image: json['image'],
      provider: json['provider'],
      id: json['_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'image': image,
      'provider': provider,
      '_id': id,
    };
  }
}
