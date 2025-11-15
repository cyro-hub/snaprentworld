import 'location_details.dart';
import 'amenities.dart';
import 'contact.dart';

class Property {
  final String id;
  final String category;
  final String type;
  final String? subType;

  final String title;
  final String description;
  final String size;
  final int? yearBuilt;
  final int? floorLevel;
  final int? bedrooms;
  final int? bathrooms;
  final int? livingRooms;
  final int? balconies;

  final List<String> images;
  final List<String> videos;

  final Location location;

  final int amount;
  final String currency;
  final String? paymentFrequency;
  final int securityDeposit;
  final bool? negotiable;

  final bool? featured;
  final Amenities? amenities;
  final Contact contact;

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
    this.subType,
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

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['_id'] as String? ?? '',
      category: json['category'] as String? ?? 'N/A',
      type: json['type'] as String? ?? 'N/A',
      subType: json['subType'] as String? ?? 'N/A',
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
      '_id': id,
      'category': category,
      'type': type,
      'subType': subType,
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
