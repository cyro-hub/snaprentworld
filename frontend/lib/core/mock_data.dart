import 'package:flutter/material.dart';

final Map<String, dynamic> sampleProperty = {
  "userId": "64f7b2c9a1234567890abcde",
  "title": "Modern Studio in Molyko",
  "description":
      "A fully tiled studio with great lighting, close to public transport and shops.",
  "images": [
    "https://example.com/images/property1.jpg",
    "https://example.com/images/property2.jpg",
  ],
  "videos": ["https://example.com/videos/property-tour.mp4"],

  // 📍 Location details
  "location": {
    "type": "Point",
    "coordinates": [9.7064, 4.1550], // [longitude, latitude]
    "country": "Cameroon",
    "city": "Buea",
    "block": "Block A",
    "street": "Molyko Street",
    "landmark": "Near UB Junction",
  },

  // 🏷️ Property Classification
  "category": "rent", // could be 'rent' or 'sale'
  "propertyType":
      "apartment", // could be apartment, duplex, studio, villa, land, etc.
  "status": "available", // available, occupied, sold, pending, etc.
  // 📏 Physical details
  "floorLevel": 2,
  "size": "45 sqm",
  "bedrooms": 1,
  "bathrooms": 1,
  "livingRooms": 1,
  "balconies": 1,
  "yearBuilt": 2020,

  // 💰 Financial details
  "rentAmount": 120000,
  "currency": "XAF",
  "paymentFrequency": "monthly",
  "securityDeposit": 60000,
  "negotiable": true, // if the price is negotiable
  // 🧰 Amenities
  "amenities": {
    "toilet": "private",
    "bathroom": "private",
    "kitchen": "private",
    "meterType": "prepaid",
    "furnished": true,
    "waterAvailable": true,
    "electricity": true,
    "internet": true,
    "parking": true,
    "balcony": true,
    "ceilingFan": true,
    "tiledFloor": true,
    "airConditioning": false,
  },

  // 📜 Rules & Restrictions
  "houseRules": {
    "smokingAllowed": false,
    "petsAllowed": true,
    "quietHours": "10PM - 6AM",
    "visitorsAllowed": true,
  },

  // 📞 Contact Information
  "contact": {
    "phone": "+237670000000",
    "whatsapp": "+237680000000",
    "agentName": "Mr. John Doe",
    "agencyName": "Bongsco Property Agency",
  },

  // 📈 Analytics
  "viewCount": 25,
  "featured": false, // highlight in search results
  "likes": 5,

  // 📅 Metadata
  "createdAt": DateTime.now().toIso8601String(),
  "updatedAt": DateTime.now().toIso8601String(),
  "expiresAt": DateTime.now().add(Duration(days: 30)).toIso8601String(),
};

final List<Map<String, dynamic>> propertyTypes = [
  {"name": "apartment", "icon": Icons.apartment},
  {"name": "house", "icon": Icons.house},
  {"name": "studio", "icon": Icons.meeting_room},
  {"name": "office", "icon": Icons.business},
  {"name": "shop", "icon": Icons.store},
  {"name": "land", "icon": Icons.landscape},
  {"name": "duplex", "icon": Icons.villa},
  {"name": "villa", "icon": Icons.home_work},
];

final List<Map<String, String>> createdAtFilterList = [
  {"name": "All", "from": "", "to": ""},
  {
    "name": "Today",
    "from": DateTime.now()
        .subtract(const Duration(hours: 24))
        .toIso8601String(),
    "to": DateTime.now().toIso8601String(),
  },
  {
    "name": "Yesterday",
    "from": DateTime.now()
        .subtract(
          Duration(
            days: 1,
            hours: DateTime.now().hour,
            minutes: DateTime.now().minute,
            seconds: DateTime.now().second,
          ),
        )
        .toIso8601String(),
    "to": DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
  },
  {
    "name": "Last 7 Days",
    "from": DateTime.now().subtract(const Duration(days: 7)).toIso8601String(),
    "to": DateTime.now().toIso8601String(),
  },
  {
    "name": "This Month",
    "from": DateTime(
      DateTime.now().year,
      DateTime.now().month,
      1,
    ).toIso8601String(),
    "to": DateTime.now().toIso8601String(),
  },
  {
    "name": "Last Month",
    "from": DateTime(
      DateTime.now().year,
      DateTime.now().month - 1,
      1,
    ).toIso8601String(),
    "to": DateTime(
      DateTime.now().year,
      DateTime.now().month,
      0,
      23,
      59,
      59,
    ).toIso8601String(),
  },
  {
    "name": "Last 3 Months",
    "from": DateTime(
      DateTime.now().year,
      DateTime.now().month - 3,
      1,
    ).toIso8601String(),
    "to": DateTime.now().toIso8601String(),
  },
];

final List<Map<String, String>> statusFilters = [
  {"name": "All", "value": ""},
  {"name": "Active", "value": "true"},
  {"name": "Inactive", "value": "false"},
];
