import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/explore_controller.dart';
import 'package:snaprent/core/models/property/property_type.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/btn_widgets/primary_btn.dart';
import 'package:snaprent/widgets/btn_widgets/secondary_btn.dart';

class ExploreFilterWidget extends ConsumerStatefulWidget {
  final List<PropertyType> types;
  final Set<String> initialSelected;
  final Function(String) onMarkerTap;

  const ExploreFilterWidget({
    Key? key,
    required this.types,
    required this.initialSelected,
    required this.onMarkerTap,
  }) : super(key: key);

  @override
  ConsumerState<ExploreFilterWidget> createState() =>
      _MultiSelectTypeDrawerState();
}

class _MultiSelectTypeDrawerState extends ConsumerState<ExploreFilterWidget> {
  late Set<String> selectedSubTypes;
  late TextEditingController _proximityCtrl;
  double _proximityValue = 5000; // default

  @override
  void initState() {
    super.initState();
    selectedSubTypes = {...widget.initialSelected};

    final filter = ref.read(exploreControllerProvider).filter;
    _proximityValue = filter.proximity;
    _proximityCtrl = TextEditingController(text: _proximityValue.toString());
  }

  void _toggleSelection(String id) {
    setState(() {
      if (selectedSubTypes.contains(id)) {
        selectedSubTypes.remove(id);
      } else {
        selectedSubTypes.add(id);
      }
    });
  }

  void _applyFilters() {
    final notifier = ref.read(exploreControllerProvider.notifier);

    final parsedProximity =
        double.tryParse(_proximityCtrl.text) ?? _proximityValue;

    notifier.setProximity(parsedProximity, widget.onMarkerTap);
    notifier.setSelectedTypes(selectedSubTypes, widget.onMarkerTap);

    Navigator.of(context).pop();
  }

  void _resetTypes() {
    final notifier = ref.read(exploreControllerProvider.notifier);

    notifier.setSelectedTypes({}, widget.onMarkerTap);
    notifier.setProximity(5000, widget.onMarkerTap);

    setState(() {
      selectedSubTypes.clear();
      _proximityCtrl.text = "5000";
    });
  }

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.only(top: 40, left: 16, right: 16),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(icon: const Icon(Icons.close), onPressed: _close),
            ],
          ),

          /// PROXIMITY INPUT FIELD
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Proximity (meters)",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _proximityCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: "Enter proximity e.g. 5000",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// LIST OF TYPES + SUBTYPES
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: widget.types.map((type) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        type.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                    ),
                    ...type.subtypes.map((sub) {
                      final isSelected = selectedSubTypes.contains(sub.id);
                      return InkWell(
                        onTap: () => _toggleSelection(sub.id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Icon(
                                isSelected
                                    ? Icons.check_box
                                    : Icons.square_outlined,
                                color: isSelected ? Colors.green : Colors.grey,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                sub.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                );
              }).toList(),
            ),
          ),

          /// ACTION BUTTONS
          Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 8,
            ),
            child: Column(
              children: [
                PrimaryBtn(onPressed: _applyFilters, text: l10n.applyFilters),
                const SizedBox(height: 8),
                SecondaryButton(text: l10n.reset, onPressed: _resetTypes),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Drawer launcher
void showMultiSelectTypeDrawer(
  BuildContext context, {
  required List<PropertyType> types,
  required Set<String> selected,
  required Function(String) onMarkerTap,
}) {
  showGeneralDialog(
    context: context,
    barrierLabel: "Type Drawer",
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(0.4),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) {
      final size = MediaQuery.of(context).size;

      return Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: ExploreFilterWidget(
              types: types,
              initialSelected: selected,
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
