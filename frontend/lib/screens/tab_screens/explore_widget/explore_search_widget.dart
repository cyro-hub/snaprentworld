import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/explore_controller.dart';
import 'package:snaprent/core/models/explore_state/explore_property_filter.dart';
import 'package:snaprent/core/models/property/property.dart';
import 'package:snaprent/core/routes_config/go_router.dart';
import 'package:snaprent/widgets/btn_widgets/primary_btn.dart';

class ExploreSearchDrawer extends ConsumerStatefulWidget {
  final Function(String) onMarkerTap;
  final ExplorePropertyFilter initialFilter;

  const ExploreSearchDrawer({
    Key? key,
    required this.initialFilter,
    required this.onMarkerTap,
  }) : super(key: key);

  @override
  ConsumerState<ExploreSearchDrawer> createState() =>
      _ExploreSearchDrawerState();
}

class _ExploreSearchDrawerState extends ConsumerState<ExploreSearchDrawer> {
  late final TextEditingController _searchController;
  late ExplorePropertyFilter _currentFilter;
  Timer? _debounce;

  List<Property> get _searchResults =>
      ref.watch(exploreControllerProvider).properties;

  bool get _isSearching => _searchController.text.isNotEmpty;

  bool get _isLoading => ref.watch(exploreControllerProvider).isLoading;

  @override
  void initState() {
    super.initState();

    _currentFilter = widget.initialFilter;

    _searchController = TextEditingController(text: _currentFilter.searchQuery);

    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () {
      final newQuery = _searchController.text.trim();

      setState(() {
        _currentFilter = _currentFilter.copyWith(searchQuery: newQuery);
      });

      ref
          .read(exploreControllerProvider.notifier)
          .setSearchQuery(newQuery, widget.onMarkerTap);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged();
  }

  void _onPropertyTapped(Property property) {
    final router = ref.read(goRouterProvider);
    router.push('/property/${property.id}', extra: property);
  }

  void _applySearchAndClose() {
    _onSearchChanged();

    Navigator.of(context).pop(_currentFilter);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 40, left: 16, right: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2), // Glass look
      ),
      child: Column(
        children: [
          /// SEARCH FIELD
          TextField(
            controller: _searchController,
            autofocus: true,
            maxLines: 1,
            decoration: InputDecoration(
              hintText: "Search in Explore...",
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[100],
              prefixIcon: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _applySearchAndClose,
              ),
              suffixIcon: _isSearching
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: _clearSearch,
                    )
                  : null,
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _isSearching && _searchResults.isEmpty
                ? Center(
                    child: Text(
                      "No results for '${_searchController.text}'",
                      style: const TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.separated(
                    itemCount: _searchResults.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 1),
                    itemBuilder: (_, index) {
                      final property = _searchResults[index];

                      return GestureDetector(
                        onTap: () => _onPropertyTapped(property),
                        child: Card(
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                property.images.isNotEmpty
                                    ? property.images.first
                                    : 'https://via.placeholder.com/60',
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(
                              property.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(property.location.city ?? ""),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          /// DONE BUTTON
          Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 8,
            ),
            child: PrimaryBtn(onPressed: _applySearchAndClose, text: "Done"),
          ),
        ],
      ),
    );
  }
}

void showExploreSearchDrawer(
  BuildContext context,
  WidgetRef ref, {
  required Function(String) onMarkerTap,
}) {
  final state = ref.watch(exploreControllerProvider);

  showGeneralDialog(
    context: context,
    barrierLabel: "Explore Search Drawer",
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(0.4),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) {
      final size = MediaQuery.of(context).size;

      return Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          type: MaterialType.transparency,
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: ExploreSearchDrawer(
              initialFilter: state.filter,
              onMarkerTap: onMarkerTap,
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, __, child) {
      return SlideTransition(
        position: Tween(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      );
    },
  );
}
