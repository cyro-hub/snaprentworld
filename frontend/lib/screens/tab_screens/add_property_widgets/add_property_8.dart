import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_draft_controller.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';

class PropertyFeaturesPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyFeaturesPage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyFeaturesPage> createState() =>
      _PropertyFeaturesPageState();
}

class _PropertyFeaturesPageState extends ConsumerState<PropertyFeaturesPage> {
  final _formKey = GlobalKey<FormState>();

  bool _isFurnished = false;
  bool _hasParking = false;
  bool _hasBalcony = false;
  bool _hasCeilingFan = false;
  bool _hasTiledFloor = false;

  @override
  void initState() {
    super.initState();
    final property = ref.read(propertyFormController).property;

    _isFurnished = property?.amenities?.features?.furnished ?? false;
    _hasParking = property?.amenities?.features?.parking ?? false;
    _hasBalcony = property?.amenities?.features?.balcony ?? false;
    _hasCeilingFan = property?.amenities?.features?.ceilingFan ?? false;
    _hasTiledFloor = property?.amenities?.features?.tiledFloor ?? false;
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
                      "Tell us select the Features of the property",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Is Funished?",
                          style: TextStyle(fontSize: 17),
                        ),
                        Transform.scale(
                          scale: .75,
                          child: Switch(
                            value: _isFurnished,
                            onChanged: (v) {
                              setState(() => _isFurnished = v);
                              notifier.updateFeatureFurnished(v);
                            },
                            activeColor: Colors.indigo,
                            inactiveTrackColor: Colors.white,
                            inactiveThumbColor: Colors.indigo,
                            trackOutlineColor: MaterialStateProperty.all(
                              const Color.fromARGB(177, 63, 81, 181),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Has Parking?",
                          style: TextStyle(fontSize: 17),
                        ),
                        Transform.scale(
                          scale: .75,
                          child: Switch(
                            value: _hasParking,
                            onChanged: (v) {
                              setState(() => _hasParking = v);
                              notifier.updateFeatureParking(v);
                            },
                            activeColor: Colors.indigo,
                            inactiveTrackColor: Colors.white,
                            inactiveThumbColor: Colors.indigo,
                            trackOutlineColor: MaterialStateProperty.all(
                              const Color.fromARGB(177, 63, 81, 181),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Has balcony?",
                          style: TextStyle(fontSize: 17),
                        ),
                        Transform.scale(
                          scale: .75,
                          child: Switch(
                            value: _hasBalcony,
                            onChanged: (v) {
                              setState(() => _hasBalcony = v);
                              notifier.updateFeatureBalcony(v);
                            },
                            activeColor: Colors.indigo,
                            inactiveTrackColor: Colors.white,
                            inactiveThumbColor: Colors.indigo,
                            trackOutlineColor: MaterialStateProperty.all(
                              const Color.fromARGB(177, 63, 81, 181),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Has Ac/Fan?",
                          style: TextStyle(fontSize: 17),
                        ),
                        Transform.scale(
                          scale: .75,
                          child: Switch(
                            value: _hasCeilingFan,
                            onChanged: (v) {
                              setState(() => _hasCeilingFan = v);
                              notifier.updateFeatureCeilingFan(v);
                            },
                            activeColor: Colors.indigo,
                            inactiveTrackColor: Colors.white,
                            inactiveThumbColor: Colors.indigo,
                            trackOutlineColor: MaterialStateProperty.all(
                              const Color.fromARGB(177, 63, 81, 181),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Are floors tiled?",
                          style: TextStyle(fontSize: 17),
                        ),
                        Transform.scale(
                          scale: .75,
                          child: Switch(
                            value: _hasTiledFloor,
                            onChanged: (v) {
                              setState(() => _hasTiledFloor = v);
                              notifier.updateFeatureTiledFloor(v);
                            },
                            activeColor: Colors.indigo,
                            inactiveTrackColor: Colors.white,
                            inactiveThumbColor: Colors.indigo,
                            trackOutlineColor: MaterialStateProperty.all(
                              const Color.fromARGB(177, 63, 81, 181),
                            ),
                          ),
                        ),
                      ],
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
