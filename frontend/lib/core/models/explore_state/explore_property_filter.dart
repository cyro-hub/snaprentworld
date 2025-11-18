import 'package:google_maps_flutter/google_maps_flutter.dart';

class ExplorePropertyFilter {
  final String? searchQuery;
  final double proximity;
  final Set<String>? types;
  final LatLng? center; // New center property

  static const _unset = Object();

  const ExplorePropertyFilter({
    this.searchQuery,
    this.types,
    this.proximity = 5000,
    this.center,
  });

  ExplorePropertyFilter copyWith({
    Object? searchQuery = _unset,
    Object? proximity = _unset,
    Object? types = _unset,
    Object? center = _unset,
  }) {
    return ExplorePropertyFilter(
      searchQuery: searchQuery == _unset
          ? this.searchQuery
          : searchQuery as String?,
      proximity: proximity == _unset
          ? this.proximity
          : (proximity as num).toDouble(),
      types: types == _unset ? this.types : types as Set<String>?,
      center: center == _unset ? this.center : center as LatLng?,
    );
  }

  Map<String, dynamic> toMap() {
    final map = {
      if (searchQuery != null && searchQuery!.isNotEmpty)
        'searchQuery': searchQuery,
      'proximity': proximity,
      if (types != null && types!.isNotEmpty) 'types': types!.join(','),
    };

    if (center != null) {
      map['lat'] = center!.latitude;
      map['lng'] = center!.longitude;
    }

    return map;
  }
}
