import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_draft_controller.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyEssentialsPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyEssentialsPage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyEssentialsPage> createState() =>
      _PropertyEssentialsPageState();
}

class _PropertyEssentialsPageState
    extends ConsumerState<PropertyEssentialsPage> {
  final _formKey = GlobalKey<FormState>();

  final List<String> _meterTypes = ["prepaid", "postpaid", "none"];

  bool _hasElectricity = false;
  bool _hasWater = false;
  bool _hasInternet = false;
  String? _meterType = "none";

  @override
  void initState() {
    super.initState();
    final property = ref.read(propertyFormController).property;

    _hasElectricity = property?.amenities?.essentials?.electricity ?? false;
    _hasInternet = property?.amenities?.essentials?.internet ?? false;
    _hasWater = property?.amenities?.essentials?.waterAvailable ?? false;
    _meterType = property?.amenities?.essentials?.meterType ?? "none";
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
                      "Tell us about the essentials of the property",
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
                          "Electricity",
                          style: TextStyle(fontSize: 17),
                        ),
                        Transform.scale(
                          scale: .75,
                          child: Switch(
                            value: _hasElectricity,
                            onChanged: (v) {
                              setState(() => _hasElectricity = v);
                              notifier.updateEssentialElectricity(v);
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
                        const Text("Water", style: TextStyle(fontSize: 17)),
                        Transform.scale(
                          scale: .75,
                          child: Switch(
                            value: _hasWater,
                            onChanged: (v) {
                              setState(() => _hasWater = v);
                              notifier.updateEssentialWaterAvailable(v);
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
                        const Text("Internet", style: TextStyle(fontSize: 17)),
                        Transform.scale(
                          scale: .75,
                          child: Switch(
                            value: _hasInternet,
                            onChanged: (v) {
                              setState(() => _hasInternet = v);
                              notifier.updateEssentialInternet(v);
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
                    const SizedBox(height: 36),
                    dropdownField(
                      label: "Meter Type",
                      value: _meterType,
                      items: _meterTypes
                          .map(
                            (f) => DropdownMenuItem(value: f, child: Text(f)),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() => _meterType = val);
                        notifier.updateEssentialMeterType(val);
                      },
                      validator: (v) => v == null ? "Select meter type" : null,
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
