import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/mock_data.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyDetailsPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyDetailsPage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyDetailsPage> createState() =>
      _PropertyDetailsPageState();
}

class _PropertyDetailsPageState extends ConsumerState<PropertyDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _sizeController;
  late TextEditingController _floorLevelController;

  @override
  void initState() {
    super.initState();
    final property = ref.read(propertyFormController).property;

    _sizeController = TextEditingController(text: property?.size ?? '');
    _floorLevelController = TextEditingController(
      text: property?.floorLevel?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _sizeController.dispose();
    _floorLevelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertyFormController);
    final notifier = ref.read(propertyFormController.notifier);
    final l10n = AppLocalizations.of(context)!;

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
                    Text(
                      l10n.tellUsAboutThePropertysKeyDetails,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),
                    dropdownField(
                      value: state.property?.type,
                      label: l10n.propertyType,
                      items: propertyTypes.map((type) {
                        String propertyTypeKey = type["name"]!.toString();
                        String localizedString = getLocalizedPropertyType(
                          l10n,
                          propertyTypeKey,
                        );
                        return DropdownMenuItem(
                          value: propertyTypeKey,
                          child: Text(localizedString),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          notifier.updateType(val);
                        }
                      },
                      validator: (v) => v == null || v.isEmpty
                          ? l10n.selectPropertyType
                          : null,
                    ),
                    const SizedBox(height: 20),
                    textField(
                      controller: _sizeController,
                      label: l10n.size,
                      hintText: 'e.g., 25m²',
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.isEmpty) return l10n.enterSize;
                        notifier.updateSize(v);
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    if (state.property?.type != "land")
                      textField(
                        controller: _floorLevelController,
                        label: l10n.floorLevel,
                        hintText: 'e.g., 2',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty)
                            return l10n.enterFloorLevel;
                          notifier.updateFloorLevel(v);
                          return null;
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                onPressed: widget.onPrevious,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 24,
                  ),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  l10n.back,
                  style: const TextStyle(color: Colors.indigo),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  if (_formKey.currentState?.validate() ?? false) {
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
