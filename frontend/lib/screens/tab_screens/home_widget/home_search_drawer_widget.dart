import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/home_controller.dart';
import 'package:snaprent/core/models/home_state/property_filter.dart';
import 'package:snaprent/core/models/property/property.dart';
import 'package:snaprent/core/routes_config/go_router.dart';
import 'package:snaprent/widgets/btn_widgets/primary_btn.dart';

class SearchDrawer extends ConsumerStatefulWidget {
  final PropertyFilter initialFilter;

  const SearchDrawer({Key? key, required this.initialFilter}) : super(key: key);

  @override
  ConsumerState<SearchDrawer> createState() => _SearchDrawerState();
}

class _SearchDrawerState extends ConsumerState<SearchDrawer> {
  late final TextEditingController _searchController;
  late PropertyFilter _currentFilter;
  Timer? _debounce;

  List<Property> get _searchResults =>
      ref.watch(homeControllerProvider).properties;
  bool get _isSearching => _searchController.text.isNotEmpty;
  bool get _isLoading => ref.watch(homeControllerProvider).isLoading;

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

      ref.read(homeControllerProvider.notifier).setSearchQuery(newQuery);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged();
  }

  void _onPropertyTapped(Property property) {
    Navigator.of(context).pop();
    final router = ref.read(goRouterProvider);

    router.push('/property/${property.id}', extra: property);
  }

  void _applySearchAndClose() {
    Navigator.of(context).pop(_currentFilter);
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(homeControllerProvider.notifier);

    return Container(
      padding: const EdgeInsets.only(top: 40, left: 16, right: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(0),
        ),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            autofocus: true,
            maxLines: null,
            minLines: 1,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              hintText: "Search properties...",
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[100],
              prefixIcon: IconButton(
                icon: const Icon(Icons.arrow_back, size: 24),
                onPressed: _applySearchAndClose,
              ),
              suffixIcon: _isSearching
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 24),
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
                      "No results found for '${_searchController.text}'",
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.separated(
                    itemCount: _searchResults.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 1),
                    itemBuilder: (context, index) {
                      final property = _searchResults[index];

                      return Directionality(
                        textDirection: TextDirection.ltr,
                        child: Dismissible(
                          key: ValueKey(property.id),
                          direction: DismissDirection.startToEnd,
                          background: Container(
                            color: Colors.orange,
                            alignment: Alignment.centerLeft,
                            child: const Padding(
                              padding: EdgeInsetsGeometry.all(16.0),
                              child: Icon(Icons.delete, color: Colors.white),
                            ),
                          ),
                          onDismissed: (direction) {
                            if (direction == DismissDirection.startToEnd) {
                              notifier.removePropertyById(property.id);
                            }
                          },
                          child: GestureDetector(
                            onTap: () => _onPropertyTapped(property),
                            child: Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(8),
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8.0),
                                  child: Image.network(
                                    property.images.isNotEmpty
                                        ? property.images.first
                                        : 'https://via.placeholder.com/60',
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                          if (loadingProgress == null)
                                            return child;
                                          return Container(
                                            width: 60,
                                            height: 60,
                                            color: Colors.grey[200],
                                            child: const Center(
                                              child: Icon(
                                                Icons.image_outlined,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          );
                                        },
                                    errorBuilder:
                                        (
                                          context,
                                          error,
                                          stackTrace,
                                        ) => Container(
                                          width: 60,
                                          height: 60,
                                          color: Colors.grey[200],
                                          child: const Center(
                                            child: Icon(
                                              Icons
                                                  .image_not_supported_outlined,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ),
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
                          ),
                        ),
                      );
                    },
                  ),
          ),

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

void showHomeSearchDrawer(BuildContext context, WidgetRef ref) {
  final state = ref.watch(homeControllerProvider);

  showGeneralDialog(
    context: context,
    barrierLabel: "Search Drawer",
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(0.4),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) {
      final double screenHeight = MediaQuery.of(context).size.height;
      final double screenWidth = MediaQuery.of(context).size.width;

      return Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            width: screenWidth,
            height: screenHeight,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(0),
                topRight: Radius.circular(0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: SearchDrawer(initialFilter: state.filter),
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
