import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/core/controllers/explore_controller.dart';
import 'package:snaprent/core/mock_data.dart';
import 'package:snaprent/l10n/app_localizations.dart';

typedef OnMarkerTapCallback = void Function(String propertyId);

class ExploreSearchAndFilterBar extends ConsumerStatefulWidget {
  final ExploreController exploreController;
  final exploreState;
  final OnMarkerTapCallback onMarkerTap;

  const ExploreSearchAndFilterBar({
    super.key,
    required this.exploreController,
    required this.exploreState,
    required this.onMarkerTap,
  });

  @override
  ConsumerState<ExploreSearchAndFilterBar> createState() =>
      _ExploreSearchAndFilterBarState();
}

class _ExploreSearchAndFilterBarState
    extends ConsumerState<ExploreSearchAndFilterBar> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final exploreController = widget.exploreController;
    final exploreState = widget.exploreState;
    final onMarkerTap = widget.onMarkerTap;

    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 4,
      right: 4,
      child: Row(
        children: [
          Expanded(
            flex: 75,
            child: Container(
              decoration: BoxDecoration(
                color: const Color.fromARGB(105, 255, 255, 255),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w400,
                ),
                decoration: InputDecoration(
                  hintText: l10n.searchProperty,
                  prefixIcon: const Icon(Icons.search, color: Colors.indigo),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 12,
                  ),
                ),
                onSubmitted: (query) {
                  exploreController.setSearchQuery(query);
                  exploreController.searchProperties(onMarkerTap: onMarkerTap);
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 20,
            child: MenuAnchor(
              menuChildren: [
                MenuItemButton(
                  onPressed: () {
                    exploreController.setSelectedPropertyType(
                      null,
                      onMarkerTap,
                    );
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.filter_alt_off, color: Colors.indigo),
                      const SizedBox(width: 8),
                      Text(
                        l10n.any,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                ...propertyTypes.map((type) {
                  final typeName = type["name"].toString();
                  return MenuItemButton(
                    onPressed: () {
                      exploreController.setSelectedPropertyType(
                        typeName,
                        onMarkerTap,
                      );
                    },
                    child: Row(
                      children: [
                        Icon(type["icon"], color: Colors.indigo),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            getLocalizedPropertyType(l10n, typeName),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
              builder: (context, controller, child) {
                return Container(
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(105, 255, 255, 255),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      controller.isOpen
                          ? controller.close()
                          : controller.open();
                    },
                    icon: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Icon(
                          exploreState.selectedPropertyType != null
                              ? propertyTypes.firstWhere(
                                  (type) =>
                                      type["name"] ==
                                      exploreState.selectedPropertyType,
                                  orElse: () => {"icon": Icons.filter_alt},
                                )["icon"]
                              : Icons.filter_alt,
                          color: Colors.indigo,
                        ),
                        const Icon(Icons.arrow_drop_down, color: Colors.indigo),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
