import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/mock_data.dart';
import 'package:snaprent/core/models/users_properties_state.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/core/services/api_service.dart';

final myPropertiesControllerProvider =
    StateNotifierProvider.autoDispose<
      MyPropertiesController,
      UsersPropertiesState
    >((ref) {
      return MyPropertiesController(ref);
    });

class MyPropertiesController extends StateNotifier<UsersPropertiesState> {
  final Ref _ref;
  final int limit = 10;
  Timer? _debounce;

  MyPropertiesController(this._ref) : super(const UsersPropertiesState()) {
    fetchProperties(isRefresh: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<dynamic> updatePropertyStatus(
    String id,
    Map<String, dynamic> updates,
  ) async {
    try {
      final data = await _ref
          .read(apiServiceProvider)
          .put('properties/$id', updates);

      if (data["success"] && data != null) {
        _ref
            .read(snackbarNotifierProvider.notifier)
            .show(data["message"], type: SnackbarType.success);

        return data["data"]["status"];
      }
    } on Exception catch (_) {
      _ref
          .read(snackbarNotifierProvider.notifier)
          .show("Error updating status", type: SnackbarType.success);
    }
  }

  Future<void> fetchProperties({bool isRefresh = false}) async {
    if (isRefresh) {
      state = state.copyWith(isLoading: true, page: 1, properties: []);
    } else {
      state = state.copyWith(isFetchingMore: true);
    }

    try {
      final selectedCreatedAtFilter = createdAtFilterList.firstWhere(
        (filter) => filter["name"] == state.selectedDate,
        orElse: () => {"from": "", "to": ""},
      );

      final selectedStatusFilter = statusFilters.firstWhere(
        (filter) => filter["name"] == state.selectedStatus,
        orElse: () => {"value": ""},
      );

      String from = selectedCreatedAtFilter["from"].toString();
      String to = selectedCreatedAtFilter["to"].toString();
      String status = selectedStatusFilter["value"] ?? "";

      final Map<String, String> filter = {
        "to": to,
        "from": from,
        "status": status,
        "limit": limit.toString(),
        "page": state.page.toString(),
        "type": state.selectedPropertyType ?? "",
      };

      final api = _ref.read(apiServiceProvider);
      final data = await api.get('properties/owner', filter);

      if (data is Map<String, dynamic> && data['data'] is List) {
        final fetchedProperties = data['data'] as List;
        final totalPages = data['meta']?['totalPages'] ?? 1;

        if (isRefresh) {
          state = state.copyWith(
            properties: List<Map<String, dynamic>>.from(fetchedProperties),
            totalPages: totalPages,
            isLoading: false,
          );
        } else {
          state = state.copyWith(
            properties: [
              ...state.properties,
              ...List<Map<String, dynamic>>.from(fetchedProperties),
            ],
            totalPages: totalPages,
            isFetchingMore: false,
          );
        }
      } else {
        throw Exception("Invalid data format from server");
      }
    } catch (e) {
      if (!mounted) return;

      state = state.copyWith(
        isLoading: false,
        isFetchingMore: false,
        error: e.toString(),
      );
    }
  }

  void setFilters({String? date, String? status, String? propertyType}) {
    state = state.copyWith(
      selectedDate: date,
      selectedStatus: status,
      selectedPropertyType: propertyType,
    );
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 600), () {
      fetchProperties(isRefresh: true);
    });
  }
}
