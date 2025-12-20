import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_draft_controller.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyAboutPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyAboutPage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyAboutPage> createState() => _PropertyAboutPageState();
}

class _PropertyAboutPageState extends ConsumerState<PropertyAboutPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _yearBuiltController;

  late TextEditingController _sizeController;
  late TextEditingController _floorLevelController;

  @override
  void initState() {
    super.initState();
    final property = ref.read(propertyFormController).property;

    _titleController = TextEditingController(text: property?.title ?? '');
    _descriptionController = TextEditingController(
      text: property?.description ?? '',
    );
    _yearBuiltController = TextEditingController(
      text: property?.yearBuilt?.toString() ?? '',
    );

    _sizeController = TextEditingController(text: property?.size ?? '');
    _floorLevelController = TextEditingController(
      text: property?.floorLevel?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _yearBuiltController.dispose();

    _sizeController.dispose();
    _floorLevelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertyFormController);
    final notifier = ref.read(propertyFormController.notifier);

    final draftState = ref.watch(propertyDraftProvider);
    final draftNotifier = ref.read(propertyDraftProvider.notifier);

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

                    textField(
                      controller: _titleController,
                      label: l10n.title,
                      hintText: l10n.titleExample,
                      onChanged: (v) => notifier.updateTitle(v),
                      validator: (v) {
                        if (v == null || v.isEmpty) return l10n.enterTitle;

                        if (v.length < 5) {
                          return "Title must be at least 5 characters";
                        }
                        if (v.length > 200) {
                          return "Title cannot exceed 200 characters";
                        }

                        notifier.updateTitle(v);
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    textField(
                      controller: _descriptionController,
                      label: l10n.description,
                      hintText: l10n.descriptionExample,
                      maxLines: 5,
                      onChanged: (v) => notifier.updateDescription(v),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return l10n.enterDescription;
                        }
                        if (v.length < 20) {
                          return "Description must be at least 20 characters";
                        }
                        if (v.length > 2000) {
                          return "Description cannot exceed 2000 characters";
                        }

                        notifier.updateDescription(v);
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    textField(
                      controller: _sizeController,
                      label: l10n.size,
                      hintText: 'e.g., 25m²',
                      keyboardType: TextInputType.number,
                      onChanged: (v) => notifier.updateSize(v),
                      validator: (v) {
                        if (v == null || v.isEmpty) return l10n.enterSize;
                        notifier.updateSize(v);
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    if (state.property?.type != "Land" &&
                        state.property?.type != "land")
                      textField(
                        controller: _floorLevelController,
                        label: l10n.floorLevel + " (optional )",
                        hintText: 'e.g., 2',
                        keyboardType: TextInputType.number,
                        onChanged: (v) => notifier.updateFloorLevel(v),
                        validator: (v) {
                          if (v != null && v.isNotEmpty) {
                            final floor = int.tryParse(v);
                            if (floor == null || floor < 0) {
                              return 'Enter a valid floor number (0 or higher)';
                            }
                            notifier.updateFloorLevel(v);
                          } else {
                            notifier.updateFloorLevel('');
                          }
                          return null;
                        },
                      ),
                    const SizedBox(height: 20),

                    if (state.property?.type != "Land" &&
                        state.property?.type != "land")
                      textField(
                        controller: _yearBuiltController,
                        label: "Year built (optional)",
                        hintText: 'e.g., 2015',
                        onChanged: (v) => notifier.updateYearBuilt(v),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v != null && v.isNotEmpty) {
                            final year = int.tryParse(v);
                            final currentYear = DateTime.now().year;
                            if (year == null ||
                                year < 1900 ||
                                year > currentYear) {
                              return "Enter a valid year between 1950 and $currentYear";
                            }
                            notifier.updateYearBuilt(v);
                          } else {
                            notifier.updateYearBuilt(null);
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
                      data: draftNotifier.buildStep2Draft(state.property!),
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
