import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/core/controllers/my_properties_controller.dart';
import 'package:snaprent/core/extensions.dart';
import 'package:snaprent/core/mock_data.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:snaprent/core/routes_config/go_router.dart';
import 'dart:ui' as ui;

import 'package:snaprent/l10n/app_localizations.dart';

class MyPropertiesScreen extends ConsumerStatefulWidget {
  const MyPropertiesScreen({super.key});

  @override
  ConsumerState<MyPropertiesScreen> createState() => _MyPropertiesScreenState();
}

class _MyPropertiesScreenState extends ConsumerState<MyPropertiesScreen> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final notifier = ref.read(myPropertiesControllerProvider.notifier);
    final state = ref.read(myPropertiesControllerProvider);
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 100 &&
        !state.isFetchingMore &&
        !state.isLoading &&
        state.page < state.totalPages) {
      notifier.fetchProperties(isRefresh: false);
    }
  }

  Future<void> _refreshProperties() async {
    await ref
        .read(myPropertiesControllerProvider.notifier)
        .fetchProperties(isRefresh: true);
  }

  Widget _buildShimmerPropertyCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 150, height: 18, color: Colors.grey[300]),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(width: 80, height: 24, color: Colors.grey[300]),
                      Container(
                        width: 100,
                        height: 36,
                        color: Colors.grey[300],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(myPropertiesControllerProvider);
    final notifier = ref.read(myPropertiesControllerProvider.notifier);

    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Filters Row
        Padding(
          padding: const EdgeInsets.only(right: 8.0, left: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Date filter
              const Icon(Icons.date_range, size: 16, color: Colors.indigo),
              const SizedBox(width: 8),
              DropdownButton<String?>(
                value: state.selectedDate,
                hint: Text("${l10n.selectDate}"),
                underline: const SizedBox(),
                onChanged: (newValue) {
                  notifier.setFilters(
                    date: newValue,
                    status: state.selectedStatus,
                    propertyType: state.selectedPropertyType,
                  );
                },
                items: createdAtFilterList.map((filter) {
                  return DropdownMenuItem<String?>(
                    value: filter['name'],
                    child: Text(filter['name'].toString()),
                  );
                }).toList(),
                menuMaxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              // const SizedBox(width: 24),
              // Status filter
              const Icon(Icons.check_circle, size: 16, color: Colors.indigo),
              const SizedBox(width: 8),
              DropdownButton<String?>(
                value: state.selectedStatus,
                underline: const SizedBox(),
                onChanged: (newValue) {
                  notifier.setFilters(
                    date: state.selectedDate,
                    status: newValue,
                    propertyType: state.selectedPropertyType,
                  );
                },
                items: statusFilters.map((filter) {
                  return DropdownMenuItem<String?>(
                    value: filter['name'],
                    child: Text(
                      getLocalizedStatus(
                        l10n,
                        filter['name'].toString().decapitalize(),
                      ),
                    ),
                  );
                }).toList(),
                menuMaxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
            ],
          ),
        ),

        SizedBox(
          height: 80,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: propertyTypes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final type = propertyTypes[index];
                final isSelected = state.selectedPropertyType == type["name"];

                return GestureDetector(
                  onTap: () {
                    notifier.setFilters(
                      date: state.selectedDate,
                      status: state.selectedStatus,
                      propertyType: isSelected ? null : type["name"],
                    );
                  },
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.indigo
                              : const Color.fromARGB(86, 252, 252, 252),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          type["icon"],
                          color: isSelected ? Colors.white : Colors.indigo,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        getLocalizedPropertyType(l10n, type["name"].toString()),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.indigo : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),

        Expanded(
          child: state.isLoading && state.properties.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : state.properties.isEmpty
              ? Center(
                  child: Text(
                    "${l10n.noPropertiesFoundTryAdjustingYourFilters}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _refreshProperties,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(
                      right: 8,
                      left: 8,
                      bottom: 80,
                    ),
                    itemCount:
                        state.properties.length +
                        (state.isFetchingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < state.properties.length) {
                        return _buildPropertyCard(
                          context,
                          state.properties[index],
                        );
                      } else {
                        return _buildShimmerPropertyCard();
                      }
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildPropertyCard(
    BuildContext context,
    Map<String, dynamic> property,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final router = ref.read(goRouterProvider);

    return StatefulBuilder(
      builder: (context, setState) {
        bool isLoading = false;
        bool isInactive = property['status'] == false;

        Future<void> toggleStatus() async {
          if (isLoading) return;
          setState(() => isLoading = true);

          try {
            final updatedStatus = await ref
                .read(myPropertiesControllerProvider.notifier)
                .updatePropertyStatus(property['_id'] as String, {
                  "status": !property['status'],
                });

            if (updatedStatus != null) {
              if (!mounted) return;
              setState(() {
                property['status'] = updatedStatus;
                isInactive = updatedStatus == false;
              });
            }
          } finally {
            if (context.mounted) {
              setState(() => isLoading = false);
            }
          }
        }

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          elevation: 3,
          shadowColor: Colors.grey.shade300,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.hardEdge,
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child:
                        property['images'] != null &&
                            property['images'].isNotEmpty &&
                            property['images'][0].isNotEmpty
                        ? Stack(
                            children: [
                              CachedNetworkImage(
                                imageUrl: property['images'][0],
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                placeholder: (context, url) =>
                                    Shimmer.fromColors(
                                      baseColor: Colors.grey[300]!,
                                      highlightColor: Colors.grey[100]!,
                                      child: Container(
                                        height: 180,
                                        width: double.infinity,
                                        color: Colors.white,
                                      ),
                                    ),
                                errorWidget: (context, url, error) => Container(
                                  height: 180,
                                  width: double.infinity,
                                  color: Colors.grey[200],
                                  child: const Icon(
                                    Icons.broken_image,
                                    size: 60,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                              if (isInactive)
                                Positioned.fill(
                                  child: BackdropFilter(
                                    filter: ui.ImageFilter.blur(
                                      sigmaX: 5.0,
                                      sigmaY: 5.0,
                                    ),
                                    child: Container(
                                      color: Colors.black.withOpacity(0.3),
                                    ),
                                  ),
                                ),
                            ],
                          )
                        : Container(
                            height: 180,
                            width: double.infinity,
                            color: Colors.grey.shade200,
                            child: const Icon(
                              Icons.home,
                              size: 60,
                              color: Colors.grey,
                            ),
                          ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              property['title'] ?? l10n.untitledProperty,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            InkWell(
                              onTap: toggleStatus,
                              child: isLoading
                                  ? Text(
                                      l10n.updating,
                                      style: const TextStyle(
                                        color: Colors.orange,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : Text(
                                      isInactive
                                          ? "${l10n.inactive}"
                                          : "${l10n.active}",
                                      style: TextStyle(
                                        color: isInactive
                                            ? Colors.red
                                            : Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          property['description'] ?? l10n.noDescriptionProvided,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ],
              ),

              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      icon: const Icon(Icons.edit, color: Colors.white),
                      onChanged: (v) {
                        if (v == 'Update Media') {
                          router.push(
                            '/update_property/media/${property["_id"]}',
                          );
                        } else if (v == 'Update') {
                          router.push('/update_property/${property["_id"]}');
                        }
                      },
                      items: [l10n.update, l10n.updateMedia].map((
                        String value,
                      ) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
