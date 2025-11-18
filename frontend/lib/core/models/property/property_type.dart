import 'package:snaprent/core/models/property/property_sub_type.dart';

class PropertyType {
  final String id;
  final String name;
  final List<PropertySubtype> subtypes;

  PropertyType({required this.id, required this.name, required this.subtypes});

  factory PropertyType.fromJson(Map<String, dynamic> json) {
    final subtypesJson = json['subtypes'] as List<dynamic>? ?? [];
    final subtypesList = subtypesJson
        .map((item) => PropertySubtype.fromJson(item as Map<String, dynamic>))
        .toList();

    return PropertyType(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      subtypes: subtypesList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'subtypes': subtypes.map((s) => s.toJson()).toList(),
    };
  }

  PropertyType copyWith({
    String? id,
    String? name,
    List<PropertySubtype>? subtypes,
  }) {
    return PropertyType(
      id: id ?? this.id,
      name: name ?? this.name,
      subtypes: subtypes ?? this.subtypes,
    );
  }
}
