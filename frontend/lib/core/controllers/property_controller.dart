import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/providers/is_loading_provider.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/core/services/api_service.dart';

class PropertyState {
  final Map<dynamic, dynamic>? propertyData;
  final List<Map<String, dynamic>>? reviews;
  final Map<String, dynamic>? reviewMetaData;

  PropertyState({this.propertyData, this.reviews, this.reviewMetaData});

  PropertyState copyWith({
    Map<dynamic, dynamic>? propertyData,
    List<Map<String, dynamic>>? reviews,
    Map<String, dynamic>? reviewMetaData,
  }) {
    return PropertyState(
      propertyData: propertyData ?? this.propertyData,
      reviews: reviews ?? this.reviews,
      reviewMetaData: reviewMetaData ?? this.reviewMetaData,
    );
  }
}

final propertyControllerProvider =
    StateNotifierProvider.family<PropertyController, PropertyState, String>((
      ref,
      propertyId,
    ) {
      return PropertyController(ref, propertyId);
    });

class PropertyController extends StateNotifier<PropertyState> {
  final Ref _ref;
  final String _propertyId;

  PropertyController(this._ref, this._propertyId) : super(PropertyState());

  Future<void> fetchReviews({
    bool loadMore = false,
    int currentPage = 1,
  }) async {
    try {
      if (loadMore) {
        currentPage++;
      } else {
        currentPage = 1;
      }

      final response = await _ref.read(apiServiceProvider).get(
        "properties/$_propertyId/rate",
        {"page": currentPage},
      );

      final newReviews = List<Map<String, dynamic>>.from(response["data"]);
      final newReviewMetaData = Map<String, dynamic>.from(response["meta"]);

      state = state.copyWith(
        reviews: loadMore ? [...?state.reviews, ...newReviews] : newReviews,
        reviewMetaData: newReviewMetaData,
      );
    } catch (e) {}
  }

  Future<void> fetchProperty() async {
    _ref.read(isLoadingProvider.notifier).state = true;
    try {
      final data = await _ref.read(apiServiceProvider).get('properties', {
        "_id": _propertyId,
      });
      final propertyData = data["data"] as Map<dynamic, dynamic>?;
      state = state.copyWith(propertyData: propertyData);
    } catch (e) {
      _ref
          .read(snackbarNotifierProvider.notifier)
          .show("Error fetching property", type: SnackbarType.error);
    } finally {
      _ref.read(isLoadingProvider.notifier).state = false;
    }
  }

  Future<void> addRate(String comment, int stars) async {
    try {
      final response = await _ref.read(apiServiceProvider).post(
        'properties/$_propertyId/rate',
        {"comment": comment, "stars": stars},
      );

      final newReview = List<Map<String, dynamic>>.from(response["data"]);

      state = state.copyWith(reviews: [...?state.reviews, ...newReview]);
    } catch (e) {}
  }

  Future<void> addViews() async {
    try {
      await _ref
          .read(apiServiceProvider)
          .post('properties/$_propertyId/view', null);
    } finally {}
  }

  Future<void> addReport(String reason) async {
    try {
      await _ref.read(apiServiceProvider).post(
        'properties/$_propertyId/report',
        {"reason": reason},
      );
    } finally {}
  }

  @override
  void dispose() {
    super.dispose();
  }
}
