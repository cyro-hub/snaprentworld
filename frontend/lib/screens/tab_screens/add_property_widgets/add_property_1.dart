import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/core/controllers/home_controller.dart';
import 'package:snaprent/core/controllers/property_draft_controller.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/models/property/property_type.dart';
import 'package:snaprent/core/models/property/property_sub_type.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyCategoryPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyCategoryPage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyCategoryPage> createState() =>
      _PropertyCategoryPageState();
}

class _PropertyCategoryPageState extends ConsumerState<PropertyCategoryPage> {
  final _formKey = GlobalKey<FormState>();

  List<PropertySubtype> _getSubtypes(
    String? typeName,
    List<PropertyType> propertyTypes,
  ) {
    if (typeName == null || typeName.isEmpty) return [];

    final typeData = propertyTypes.firstWhere(
      (type) => type.name == typeName,
      orElse: () => PropertyType(name: '', id: '', subtypes: const []),
    );
    return typeData.subtypes;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertyFormController);
    final notifier = ref.read(propertyFormController.notifier);

    final homeState = ref.watch(homeControllerProvider);

    final l10n = AppLocalizations.of(context)!;

    final currentPropertyType = state.property?.type;
    final currentSubtypes = _getSubtypes(currentPropertyType, homeState.types);

    final draftState = ref.watch(propertyDraftProvider);
    final draftNotifier = ref.read(propertyDraftProvider.notifier);

    final typeNames = homeState.types.map((t) => t.name).toList();
    final safeTypeValue = typeNames.contains(currentPropertyType)
        ? currentPropertyType
        : null;

    final subtypeNames = currentSubtypes.map((st) => st.name).toList();
    final safeSubTypeValue = subtypeNames.contains(state.property?.subType)
        ? state.property?.subType
        : null;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    const Text(
                      "Select property category and type",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),

                    dropdownField(
                      value: state.property?.category.isEmpty == true
                          ? null
                          : state.property?.category,
                      label: "category",
                      items: ["rent", "sale"].map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          notifier.updateCategory(val);

                          notifier.updateType('');
                          notifier.updateTypeId('');
                          notifier.updateSubType(null, null);
                        }
                      },
                      validator: (v) => v == null || v.isEmpty
                          ? "selectPropertyCategory"
                          : null,
                    ),

                    const SizedBox(height: 20),

                    dropdownField(
                      value: safeTypeValue,
                      label: l10n.propertyType,
                      items: homeState.types.map((type) {
                        final typeName = type.name;
                        final localizedString = getLocalizedPropertyType(
                          l10n,
                          typeName,
                        );

                        return DropdownMenuItem<String>(
                          value: typeName,
                          child: Text(localizedString),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          final selectedType = homeState.types.firstWhere(
                            (t) => t.name == val,
                          );

                          notifier.updateSubType(null, null);

                          notifier.updateType(val);
                          notifier.updateTypeId(selectedType.id);
                        }
                      },
                      validator: (v) => v == null || v.isEmpty
                          ? l10n.selectPropertyType
                          : null,
                    ),

                    const SizedBox(height: 20),

                    if (currentSubtypes.isNotEmpty)
                      dropdownField(
                        value: safeSubTypeValue,
                        label: "propertySubType",
                        items: currentSubtypes.map((subType) {
                          return DropdownMenuItem<String>(
                            value: subType.name,
                            child: Text(subType.name),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            final selectedSubType = currentSubtypes.firstWhere(
                              (sub) => sub.name == val,
                            );

                            notifier.updateSubType(
                              selectedSubType.name,
                              selectedSubType.id,
                            );
                          }
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () async {
                  FocusScope.of(context).unfocus();
                  if (_formKey.currentState?.validate() ?? false) {
                    await draftNotifier.saveDraft(
                      data: draftNotifier.buildStep1Draft(state.property!),
                    );
                    widget.onNext();
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 24,
                  ),
                  backgroundColor: Colors.indigo,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  l10n.next,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
