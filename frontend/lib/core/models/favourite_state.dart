class FavouriteState {
  final List<Map<String, dynamic>> favouriteProperties;
  final bool isLoading;

  FavouriteState({this.favouriteProperties = const [], this.isLoading = false});

  FavouriteState copyWith({
    List<Map<String, dynamic>>? favouriteProperties,
    bool? isLoading,
  }) {
    return FavouriteState(
      favouriteProperties: favouriteProperties ?? this.favouriteProperties,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
