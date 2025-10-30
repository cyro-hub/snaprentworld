import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyRulesPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyRulesPage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyRulesPage> createState() => _PropertyRulesPageState();
}

class _PropertyRulesPageState extends ConsumerState<PropertyRulesPage> {
  final _formKey = GlobalKey<FormState>();
  late String _quietHours;

  @override
  void initState() {
    super.initState();
    final property = ref.read(propertyFormController).property;

    _quietHours = property?.houseRules?['quietHours'] ?? 'No quiet hours';

    // Update provider safely after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(propertyFormController.notifier)
          .updateHouseRule("quietHours", _quietHours);
    });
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
                      l10n.whatAreSomeOfTheRulesOfTheProperty,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),
                    buildTextAndWidget(
                      label: "${l10n.isSmokingAllowed}",
                      trailing: Transform.scale(
                        scale: .60,
                        child: Switch(
                          value:
                              state.property?.houseRules?["smokingAllowed"] ??
                              false,
                          onChanged: (val) {
                            notifier.updateHouseRule('smokingAllowed', val);
                          },
                          activeColor: Colors.indigo,
                          inactiveTrackColor: Colors.white,
                          inactiveThumbColor: Colors.indigo,
                          trackOutlineColor: MaterialStateProperty.all(
                            const Color.fromARGB(177, 63, 81, 181),
                          ),
                        ),
                      ),
                    ),
                    buildTextAndWidget(
                      label: "${l10n.arePetsAllowed}",
                      trailing: Transform.scale(
                        scale: .60,
                        child: Switch(
                          value:
                              state.property?.houseRules?["petsAllowed"] ??
                              false,
                          onChanged: (val) {
                            notifier.updateHouseRule('petsAllowed', val);
                          },
                          activeColor: Colors.indigo,
                          inactiveTrackColor: Colors.white,
                          inactiveThumbColor: Colors.indigo,
                          trackOutlineColor: MaterialStateProperty.all(
                            const Color.fromARGB(177, 63, 81, 181),
                          ),
                        ),
                      ),
                    ),
                    buildTextAndWidget(
                      label: l10n.areVisitorsAllowed,
                      trailing: Transform.scale(
                        scale: .60,
                        child: Switch(
                          value:
                              state.property?.houseRules?["visitorsAllowed"] ??
                              false,
                          onChanged: (val) {
                            notifier.updateHouseRule('visitorsAllowed', val);
                          },
                          activeColor: Colors.indigo,
                          inactiveTrackColor: Colors.white,
                          inactiveThumbColor: Colors.indigo,
                          trackOutlineColor: MaterialStateProperty.all(
                            const Color.fromARGB(177, 63, 81, 181),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    dropdownField(
                      value: _quietHours,
                      label: l10n.selectQuietHours,
                      items: [
                        const DropdownMenuItem(
                          value: '10 PM - 6 AM',
                          child: Text('10 PM - 6 AM'),
                        ),
                        const DropdownMenuItem(
                          value: '9 PM - 7 AM',
                          child: Text('9 PM - 7 AM'),
                        ),
                        const DropdownMenuItem(
                          value: '11 PM - 5 AM',
                          child: Text('11 PM - 5 AM'),
                        ),
                        DropdownMenuItem(
                          value: 'No quiet hours',
                          child: Text(l10n.noQuietHours),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _quietHours = val);
                          notifier.updateHouseRule("quietHours", val);
                        }
                      },
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return l10n.selectQuietHours;
                        }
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
