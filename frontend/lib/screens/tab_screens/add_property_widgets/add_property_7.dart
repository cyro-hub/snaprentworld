import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_draft_controller.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyFacilitiesPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyFacilitiesPage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyFacilitiesPage> createState() =>
      _PropertyFacilitiesPageState();
}

class _PropertyFacilitiesPageState
    extends ConsumerState<PropertyFacilitiesPage> {
  final _formKey = GlobalKey<FormState>();

  final List<String> _types = ["shared", "private", "none"];

  String? _bathroom = "none";
  String? _toilet = "none";
  String? _kitchen = "none";

  @override
  void initState() {
    super.initState();
    final property = ref.read(propertyFormController).property;

    _bathroom = property?.amenities?.facilities?.bathroom ?? "none";
    _toilet = property?.amenities?.facilities?.toilet ?? "none";
    _kitchen = property?.amenities?.facilities?.kitchen ?? "none";
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(propertyFormController.notifier);
    final l10n = AppLocalizations.of(context)!;

    final state = ref.watch(propertyFormController);

    final draftState = ref.watch(propertyDraftProvider);
    final draftNotifier = ref.read(propertyDraftProvider.notifier);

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
                      "Tell us about the Facilities of the property",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),
                    dropdownField(
                      label: "Toilet",
                      value: _toilet,
                      items: _types
                          .map(
                            (f) => DropdownMenuItem(value: f, child: Text(f)),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() => _toilet = val);
                        notifier.updateFacilityToilet(val);
                      },
                      validator: (v) => v == null ? "Select toilet type" : null,
                    ),
                    const SizedBox(height: 20),
                    dropdownField(
                      label: "Bathroom",
                      value: _bathroom,
                      items: _types
                          .map(
                            (f) => DropdownMenuItem(value: f, child: Text(f)),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() => _bathroom = val);
                        notifier.updateFacilityBathroom(val);
                      },
                      validator: (v) =>
                          v == null ? "Select bathroom type" : null,
                    ),
                    const SizedBox(height: 20),
                    dropdownField(
                      label: "Kitchen",
                      value: _kitchen,
                      items: _types
                          .map(
                            (f) => DropdownMenuItem(value: f, child: Text(f)),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() => _kitchen = val);
                        notifier.updateFacilityKitchen(val);
                      },
                      validator: (v) =>
                          v == null ? "Select payment frequency" : null,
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
                      data: draftNotifier.buildStep6Draft(state.property!),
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
