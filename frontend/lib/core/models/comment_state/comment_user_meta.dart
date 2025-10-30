class UserMeta {
  final String fullName;
  final String image;
  final String? id;

  UserMeta({required this.fullName, required this.image, this.id});

  factory UserMeta.fromJson(Map<String, dynamic> json) {
    return UserMeta(
      fullName: json['fullName'] ?? 'Anonymous',
      image: json['image'] ?? "",
      id: json['_id'],
    );
  }
}

class ParentUserMeta {
  final String fullName;

  ParentUserMeta({required this.fullName});

  factory ParentUserMeta.fromJson(Map<String, dynamic> json) {
    return ParentUserMeta(fullName: json['fullName'] ?? 'Anonymous');
  }
}
