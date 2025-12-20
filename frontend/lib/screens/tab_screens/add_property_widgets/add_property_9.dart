import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_draft_controller.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyHouseRulesPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyHouseRulesPage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyHouseRulesPage> createState() =>
      _PropertyHouseRulesPageState();
}

class _PropertyHouseRulesPageState
    extends ConsumerState<PropertyHouseRulesPage> {
  final _formKey = GlobalKey<FormState>();

  final List<String> quietHoursList = [
    "None",
    "6:00 PM - 8:00 AM",
    "7:00 PM - 8:00 AM",
    "8:00 PM - 8:00 AM",
    "9:00 PM - 8:00 AM",
    "10:00 PM - 7:00 AM",
    "10:00 PM - 8:00 AM",
    "11:00 PM - 7:00 AM",
    "11:00 PM - 8:00 AM",
    "12:00 AM - 7:00 AM",
    "12:00 AM - 8:00 AM",
  ];

  bool isSmokingAllowed = false;
  bool isPetAllowed = false;
  bool isVisistorAllowed = false;
  String? quietHours = "None";

  @override
  void initState() {
    super.initState();
    final property = ref.read(propertyFormController).property;

    isSmokingAllowed = property?.houseRules?.smokingAllowed ?? false;
    isPetAllowed = property?.houseRules?.petsAllowed ?? false;
    isVisistorAllowed = property?.houseRules?.visitorsAllowed ?? false;
    quietHours = property?.houseRules?.quietHours;

    if (!quietHoursList.contains(quietHours)) {
      quietHours = "None";
    }

    Future.microtask(() async {
      final notifier = ref.read(propertyFormController.notifier);

      notifier.updateHouseRulesQuietHours(quietHours!.toLowerCase());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final state = ref.watch(propertyFormController);

    final draftState = ref.watch(propertyDraftProvider);
    final draftNotifier = ref.read(propertyDraftProvider.notifier);

    return Consumer(
      builder: (context, ref, child) {
        final notifier = ref.read(propertyFormController.notifier);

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
                          "Tell us about the property house rules",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Smoking Allowed
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Smoking Allowed",
                              style: TextStyle(fontSize: 17),
                            ),
                            Transform.scale(
                              scale: .75,
                              child: Switch(
                                value: isSmokingAllowed,
                                onChanged: (v) {
                                  setState(() => isSmokingAllowed = v);
                                  notifier.updateHouseRulesSmokingAllowed(v);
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

                        // Pets Allowed
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Pets Allowed",
                              style: TextStyle(fontSize: 17),
                            ),
                            Transform.scale(
                              scale: .75,
                              child: Switch(
                                value: isPetAllowed,
                                onChanged: (v) {
                                  setState(() => isPetAllowed = v);
                                  notifier.updateHouseRulesPetAllowed(v);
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

                        // Visitors Allowed
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Visitors Allowed",
                              style: TextStyle(fontSize: 17),
                            ),
                            Transform.scale(
                              scale: .75,
                              child: Switch(
                                value: isVisistorAllowed,
                                onChanged: (v) {
                                  setState(() => isVisistorAllowed = v);
                                  notifier.updateHouseRulesVisitorsAllowed(v);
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

                        // Quiet Hours Dropdown
                        dropdownField(
                          label: "Quiet Hours",
                          value: quietHours,
                          items: quietHoursList
                              .map(
                                (f) =>
                                    DropdownMenuItem(value: f, child: Text(f)),
                              )
                              .toList(),
                          onChanged: (val) {
                            setState(() => quietHours = val);
                            notifier.updateHouseRulesQuietHours(val);
                          },
                          validator: (v) =>
                              v == null ? "Please select quiet hours" : null,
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
                  // Back Button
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

                  // Next Button
                  ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState?.validate() ?? false) {
                        await draftNotifier.saveDraft(
                          data: draftNotifier.buildStep9Draft(state.property!),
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
      },
    );
  }
}
