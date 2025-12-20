import 'package:snaprent/core/models/property/houseRules.dart';

import 'location_details.dart';
import 'amenities.dart';
import 'contact.dart';

class Property {
  final String id;
  final String category;
  final String type;
  final String typeId;
  final String? subType;
  final String subTypeId;

  final String title;
  final String description;
  final String size;
  final int? yearBuilt;
  final int? floorLevel;

  final int? bedrooms;
  final int? bathrooms;
  final int? livingRooms;
  final int? balconies;

  final List<String> images; // pending upload handling
  final List<String> videos; // pending upload handling

  final Location location;

  final int amount;
  final String currency;
  final String? paymentFrequency;
  final int securityDeposit;
  final bool? negotiable;

  final bool? featured;
  final Amenities? amenities;
  final Contact contact;

  final HouseRules? houseRules;

  final int likeCount;
  final int dislikeCount;
  final int viewCount;
  final int commentCount;
  final double averageRating;
  final int reportCount;

  final String status;
  final bool hasViewed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? expiresAt;
  final DateTime? lastActivatedAt;

  final double distance;

  Property({
    required this.id,
    required this.category,
    required this.type,
    required this.typeId,
    this.subType,
    required this.subTypeId,
    this.hasViewed = false,
    required this.title,
    required this.description,
    required this.size,
    this.yearBuilt,
    this.floorLevel,
    this.bedrooms,
    this.bathrooms,
    this.livingRooms,
    this.balconies,
    required this.images,
    required this.videos,
    required this.location,
    required this.amount,
    required this.currency,
    this.paymentFrequency,
    required this.securityDeposit,
    this.negotiable,
    this.featured,
    this.amenities,
    this.houseRules,
    required this.contact,
    required this.likeCount,
    required this.dislikeCount,
    required this.viewCount,
    required this.commentCount,
    required this.averageRating,
    required this.reportCount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.expiresAt,
    this.lastActivatedAt,
    this.distance = 0,
  });

  factory Property.empty() {
    final now = DateTime.now();
    return Property(
      id: '',
      category: '',
      type: '',
      typeId: '',
      subType: null,
      subTypeId: '',
      title: '',
      description: '',
      size: '',
      yearBuilt: null,
      floorLevel: null,
      bedrooms: null,
      bathrooms: null,
      livingRooms: null,
      balconies: null,
      images: [],
      videos: [],
      location: Location.empty(),
      amount: 0,
      currency: 'XAF', // Default currency placeholder
      paymentFrequency: null,
      securityDeposit: 0,
      negotiable: null,
      featured: null,
      amenities: null,
      houseRules: null,
      contact: Contact.empty(),
      likeCount: 0,
      dislikeCount: 0,
      viewCount: 0,
      commentCount: 0,
      averageRating: 0.0,
      reportCount: 0,
      status: 'draft',
      hasViewed: false,
      createdAt: now,
      updatedAt: now,
      expiresAt: null,
      lastActivatedAt: null,
      distance: 0.0,
    );
  }

  Property copyWith({
    String? id,
    String? category,
    String? type,
    String? typeId,
    String? subType,
    String? subTypeId,
    String? title,
    String? description,
    String? size,
    int? yearBuilt,
    int? floorLevel,
    int? bedrooms,
    int? bathrooms,
    int? livingRooms,
    int? balconies,
    List<String>? images,
    List<String>? videos,
    Location? location,
    int? amount,
    String? currency,
    String? paymentFrequency,
    int? securityDeposit,
    bool? negotiable,
    bool? featured,
    Amenities? amenities,
    HouseRules? houseRules,
    Contact? contact,
    int? likeCount,
    int? dislikeCount,
    int? viewCount,
    int? commentCount,
    double? averageRating,
    int? reportCount,
    String? status,
    bool? hasViewed,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? expiresAt,
    DateTime? lastActivatedAt,
    double? distance,
  }) {
    return Property(
      id: id ?? this.id,
      category: category ?? this.category,
      type: type ?? this.type,
      typeId: typeId ?? this.typeId,
      subType: subType ?? this.subType,
      subTypeId: subTypeId ?? this.subTypeId,
      title: title ?? this.title,
      description: description ?? this.description,
      size: size ?? this.size,
      yearBuilt: yearBuilt ?? this.yearBuilt,
      floorLevel: floorLevel ?? this.floorLevel,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      livingRooms: livingRooms ?? this.livingRooms,
      balconies: balconies ?? this.balconies,
      images: images ?? this.images,
      videos: videos ?? this.videos,
      location: location ?? this.location,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      paymentFrequency: paymentFrequency ?? this.paymentFrequency,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      negotiable: negotiable ?? this.negotiable,
      featured: featured ?? this.featured,
      amenities: amenities ?? this.amenities,
      houseRules: houseRules ?? this.houseRules,
      contact: contact ?? this.contact,
      likeCount: likeCount ?? this.likeCount,
      dislikeCount: dislikeCount ?? this.dislikeCount,
      viewCount: viewCount ?? this.viewCount,
      commentCount: commentCount ?? this.commentCount,
      averageRating: averageRating ?? this.averageRating,
      reportCount: reportCount ?? this.reportCount,
      status: status ?? this.status,
      hasViewed: hasViewed ?? this.hasViewed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      lastActivatedAt: lastActivatedAt ?? this.lastActivatedAt,
      distance: distance ?? this.distance,
    );
  }

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['_id'] as String? ?? '',
      category: json['category'] as String? ?? 'N/A',
      type: json['type'] as String? ?? 'N/A',
      typeId: json['typeId'] as String? ?? '',
      subType: json['subType'] as String? ?? 'N/A',
      subTypeId: json['subTypeId'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled',
      description: json['description'] as String? ?? '',
      size: json['size'] as String? ?? '',
      hasViewed: json['hasViewed'] as bool? ?? false,
      yearBuilt: json['yearBuilt'] is int ? json['yearBuilt'] : null,
      floorLevel: json['floorLevel'] is int ? json['floorLevel'] : null,
      bedrooms: json['bedrooms'] is int ? json['bedrooms'] : null,
      bathrooms: json['bathrooms'] is int ? json['bathrooms'] : null,
      livingRooms: json['livingRooms'] is int ? json['livingRooms'] : null,
      balconies: json['balconies'] is int ? json['balconies'] : null,
      images:
          (json['images'] as List?)?.map((e) => e.toString()).toList() ?? [],
      videos:
          (json['videos'] as List?)?.map((e) => e.toString()).toList() ?? [],
      location: json['location'] != null
          ? Location.fromJson(json['location'] as Map<String, dynamic>)
          : Location.empty(),
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String? ?? '',
      paymentFrequency: json['paymentFrequency'] as String? ?? '',
      securityDeposit: json['securityDeposit'] as int? ?? 0,
      negotiable: json['negotiable'] as bool? ?? false,
      featured: json['featured'] as bool? ?? false,
      amenities: json['amenities'] != null
          ? Amenities.fromJson(json['amenities'] as Map<String, dynamic>)
          : null,
      houseRules: json['houseRules'] != null
          ? HouseRules.fromJson(json['houseRules'] as Map<String, dynamic>)
          : null,
      contact: json['contact'] != null
          ? Contact.fromJson(json['contact'] as Map<String, dynamic>)
          : Contact.empty(),
      likeCount: json['likeCount'] as int? ?? 0,
      dislikeCount: json['dislikeCount'] as int? ?? 0,
      viewCount: json['viewCount'] as int? ?? 0,
      commentCount: json['commentCount'] as int? ?? 0,
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
      reportCount: json['reportCount'] as int? ?? 0,
      status: json['status'] as String? ?? 'inactive',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt']) ?? DateTime.now()
          : DateTime.now(),
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'])
          : null,
      distance: json['distance'] as double? ?? 0,
      lastActivatedAt: json['lastActivatedAt'] != null
          ? DateTime.tryParse(json['lastActivatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      // '_id': id,
      'category': category,
      'type': type,
      'typeId': typeId,
      'subType': subType,
      'subTypeId': subTypeId,
      'title': title,
      'description': description,
      'size': size,
      'yearBuilt': yearBuilt,
      'floorLevel': floorLevel,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'livingRooms': livingRooms,
      'balconies': balconies,
      "distance": distance,
      'images': images,
      'videos': videos,
      'location': location.toJson(),
      'amount': amount,
      'currency': currency,
      'paymentFrequency': paymentFrequency,
      'securityDeposit': securityDeposit,
      'negotiable': negotiable,
      'featured': featured,
      'amenities': amenities?.toJson(),
      'houseRules': houseRules?.toJson(),
      'contact': contact.toJson(),
      'likeCount': likeCount,
      'dislikeCount': dislikeCount,
      'viewCount': viewCount,
      'commentCount': commentCount,
      'averageRating': averageRating,
      'reportCount': reportCount,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'lastActivatedAt': lastActivatedAt?.toIso8601String(),
    };
  }
}
