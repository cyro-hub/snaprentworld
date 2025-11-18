import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/home_controller.dart';
import 'package:snaprent/core/models/property/property_type.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/btn_widgets/primary_btn.dart';
import 'package:snaprent/widgets/btn_widgets/secondary_btn.dart';

class MultiSelectTypeDrawer extends ConsumerStatefulWidget {
  final List<PropertyType> types;
  final Set<String> initialSelected;

  const MultiSelectTypeDrawer({
    Key? key,
    required this.types,
    required this.initialSelected,
  }) : super(key: key);

  @override
  ConsumerState<MultiSelectTypeDrawer> createState() =>
      _MultiSelectTypeDrawerState();
}

class _MultiSelectTypeDrawerState extends ConsumerState<MultiSelectTypeDrawer> {
  late Set<String> selectedSubTypes;

  @override
  void initState() {
    super.initState();
    selectedSubTypes = {...widget.initialSelected};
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
    final homeNotifier = ref.read(homeControllerProvider.notifier);
    final currentFilter = ref.read(homeControllerProvider).filter;

    final updatedFilter = currentFilter.copyWith(
      types: selectedSubTypes.isEmpty ? null : selectedSubTypes,
    );

    homeNotifier.setFilters(updatedFilter);

    Navigator.of(context).pop(updatedFilter);
  }

  void _resetTypes() {
    final homeNotifier = ref.read(homeControllerProvider.notifier);
    final currentFilter = ref.read(homeControllerProvider).filter;

    final updatedFilter = currentFilter.copyWith(types: null);

    homeNotifier.setFilters(updatedFilter);

    setState(() {
      selectedSubTypes.clear();
    });
  }

  void _close() {
    Navigator.of(context).pop();
  }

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

          /// BODY LIST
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

void showMultiSelectTypeDrawer(
  BuildContext context, {
  required List<PropertyType> types,
  required Set<String> selected,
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
          child: Container(
            width: size.width,
            height: size.height,
            decoration: const BoxDecoration(color: Colors.white),
            child: MultiSelectTypeDrawer(
              types: types,
              initialSelected: selected, // Pass current selections here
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
