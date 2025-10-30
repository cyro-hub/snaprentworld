class UsersPropertiesState {
  final bool isLoading;
  final bool isFetchingMore;
  final List<Map<String, dynamic>> properties;
  final int page;
  final int totalPages;
  final String? error;
  final String selectedStatus;
  final String? selectedDate;
  final String? selectedPropertyType;

  const UsersPropertiesState({
    this.isLoading = true,
    this.isFetchingMore = false,
    this.properties = const [],
    this.page = 1,
    this.totalPages = 1,
    this.error,
    this.selectedStatus = "All",
    this.selectedDate,
    this.selectedPropertyType,
  });

  UsersPropertiesState copyWith({
    bool? isLoading,
    bool? isFetchingMore,
    List<Map<String, dynamic>>? properties,
    int? page,
    int? totalPages,
    String? error,
    String? selectedStatus,
    String? selectedDate,
    Object? selectedPropertyType = _unset,
  }) {
    return UsersPropertiesState(
      isLoading: isLoading ?? this.isLoading,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
      properties: properties ?? this.properties,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      error: error,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedPropertyType: selectedPropertyType == _unset
          ? this.selectedPropertyType
          : selectedPropertyType as String?,
    );
  }
}

const _unset = Object();
