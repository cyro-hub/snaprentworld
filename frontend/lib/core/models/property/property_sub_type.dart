class PropertySubtype {
  final String id;
  final String name;

  PropertySubtype({required this.id, required this.name});

  factory PropertySubtype.fromJson(Map<String, dynamic> json) {
    return PropertySubtype(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }

  PropertySubtype copyWith({String? id, String? name}) {
    return PropertySubtype(id: id ?? this.id, name: name ?? this.name);
  }
}
