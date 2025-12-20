class HouseRules {
  final bool smokingAllowed;
  final bool petsAllowed;
  final String quietHours;
  final bool visitorsAllowed;

  HouseRules({
    required this.smokingAllowed,
    required this.petsAllowed,
    required this.quietHours,
    required this.visitorsAllowed,
  });

  factory HouseRules.empty() {
    return HouseRules(
      smokingAllowed: false,
      petsAllowed: false,
      quietHours: '',
      visitorsAllowed: false,
    );
  }

  factory HouseRules.fromJson(Map<String, dynamic> json) {
    return HouseRules(
      smokingAllowed: json['smokingAllowed'] as bool,
      petsAllowed: json['petsAllowed'] as bool,
      quietHours: json['quietHours'] as String,
      visitorsAllowed: json['visitorsAllowed'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'smokingAllowed': smokingAllowed,
      'petsAllowed': petsAllowed,
      'quietHours': quietHours,
      'visitorsAllowed': visitorsAllowed,
    };
  }

  HouseRules copyWith({
    bool? smokingAllowed,
    bool? petsAllowed,
    String? quietHours,
    bool? visitorsAllowed,
  }) {
    return HouseRules(
      smokingAllowed: smokingAllowed ?? this.smokingAllowed,
      petsAllowed: petsAllowed ?? this.petsAllowed,
      quietHours: quietHours ?? this.quietHours,
      visitorsAllowed: visitorsAllowed ?? this.visitorsAllowed,
    );
  }
}
