import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_draft_controller.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyInteriorDetails extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyInteriorDetails({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyInteriorDetails> createState() =>
      _PropertyInteriorDetailsState();
}

class _PropertyInteriorDetailsState
    extends ConsumerState<PropertyInteriorDetails> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _bedroomsController;
  late TextEditingController _bathroomsController;
  late TextEditingController _livingRoomsController;
  late TextEditingController _balconiesController;

  @override
  void initState() {
    super.initState();

    final property = ref.read(propertyFormController).property;

    _bedroomsController = TextEditingController(
      text: property?.bedrooms?.toString() ?? '',
    );

    _bathroomsController = TextEditingController(
      text: property?.bathrooms?.toString() ?? '',
    );

    _livingRoomsController = TextEditingController(
      text: property?.livingRooms?.toString() ?? '',
    );

    _balconiesController = TextEditingController(
      text: property?.balconies?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _livingRoomsController.dispose();
    _balconiesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(propertyFormController.notifier);
    final l10n = AppLocalizations.of(context)!;

    final draftState = ref.watch(propertyDraftProvider);
    final draftNotifier = ref.read(propertyDraftProvider.notifier);

    final state = ref.watch(propertyFormController);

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

                    const SizedBox(height: 30),

                    textField(
                      controller: _bedroomsController,
                      label: "Bedrooms",
                      keyboardType: TextInputType.number,
                      onChanged: (v) => notifier.updateBedrooms(v),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return "Please enter number of bedrooms";
                        }
                        final value = int.tryParse(v);
                        if (value == null || value < 0) {
                          return "Enter a valid number";
                        }
                        notifier.updateBedrooms(value.toString());
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    textField(
                      controller: _bathroomsController,
                      label: "Bathrooms (optional)",
                      keyboardType: TextInputType.number,
                      onChanged: (v) => notifier.updateBathrooms(v),
                      validator: (v) {
                        if (v != null && v.isNotEmpty) {
                          final value = int.tryParse(v);
                          if (value == null || value < 0) {
                            return "Enter a valid number";
                          }
                          notifier.updateBathrooms(value.toString());
                        } else {
                          notifier.updateBathrooms(null);
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    textField(
                      controller: _livingRoomsController,
                      label: "Living Rooms (optional)",
                      keyboardType: TextInputType.number,
                      onChanged: (v) => notifier.updateLivingRooms(v),
                      validator: (v) {
                        if (v != null && v.isNotEmpty) {
                          final value = int.tryParse(v);
                          if (value == null || value < 0) {
                            return "Enter a valid number";
                          }
                          notifier.updateLivingRooms(value.toString());
                        } else {
                          notifier.updateLivingRooms(null);
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    textField(
                      controller: _balconiesController,
                      label: "Balconies (optional)",
                      keyboardType: TextInputType.number,
                      onChanged: (v) => notifier.updateBalconies(v),
                      validator: (v) {
                        if (v != null && v.isNotEmpty) {
                          final value = int.tryParse(v);
                          if (value == null || value < 0) {
                            return "Enter a valid number";
                          }
                          notifier.updateBalconies(value.toString());
                        } else {
                          notifier.updateBalconies(null);
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),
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
                onPressed: () async {
                  FocusScope.of(context).unfocus();

                  if (_formKey.currentState?.validate() ?? false) {
                    await draftNotifier.saveDraft(
                      data: draftNotifier.buildStep3Draft(state.property!),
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
