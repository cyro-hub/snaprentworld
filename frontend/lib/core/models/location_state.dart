class UserLocation {
  final double? latitude;
  final double? longitude;
  final String? country;
  final String? city;
  final String? isoCountryCode;
  final String? error;
  final bool isLoading;
  UserLocation({
    this.latitude,
    this.longitude,
    this.country,
    this.city,
    this.isoCountryCode,
    this.error,
    this.isLoading = false,
  });

  UserLocation copyWith({
    double? latitude,
    double? longitude,
    String? country,
    String? city,
    String? isoCountryCode,
    String? error,
    bool? isLoading,
  }) {
    return UserLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      country: country ?? this.country,
      city: city ?? this.city,
      isoCountryCode: isoCountryCode ?? this.isoCountryCode,
      error: error ?? this.error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
