import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyInterior2Page extends ConsumerWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyInterior2Page({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(propertyFormController);
    final notifier = ref.read(propertyFormController.notifier);
    final formKey = GlobalKey<FormState>();

    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      "${l10n.tellUsMoreAboutTheBasicAmenitiesOfTheProperty}",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),
                    buildTextAndWidget(
                      label: "${l10n.isItFurnished}",
                      trailing: Transform.scale(
                        scale: .60,
                        child: Switch(
                          value:
                              state.property?.amenities?["furnished"] ?? false,
                          onChanged: (val) {
                            notifier.updateAmenity('furnished', val);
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
                      label: "${l10n.isWaterAvailable}",
                      trailing: Transform.scale(
                        scale: .60,
                        child: Switch(
                          value:
                              state.property?.amenities?["waterAvailable"] ??
                              false,
                          onChanged: (val) {
                            notifier.updateAmenity('waterAvailable', val);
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
                      label: "${l10n.isThereElectricity}",
                      trailing: Transform.scale(
                        scale: .60,
                        child: Switch(
                          value:
                              state.property?.amenities?["electricity"] ??
                              false,
                          onChanged: (val) {
                            notifier.updateAmenity('electricity', val);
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
                      label: "${l10n.isThereFreeInternet}",
                      trailing: Transform.scale(
                        scale: .60,
                        child: Switch(
                          value:
                              state.property?.amenities?["internet"] ?? false,
                          onChanged: (val) {
                            notifier.updateAmenity('internet', val);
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
                      label: "${l10n.isParkingAvailable}",
                      trailing: Transform.scale(
                        scale: .60,
                        child: Switch(
                          value: state.property?.amenities?["parking"] ?? false,
                          onChanged: (val) {
                            notifier.updateAmenity('parking', val);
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
                      label: "Is there a balcony?",
                      trailing: Transform.scale(
                        scale: .60,
                        child: Switch(
                          value: state.property?.amenities?["balcony"] ?? false,
                          onChanged: (val) {
                            notifier.updateAmenity('balcony', val);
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
                      label: "Is there ceiling Fan or AC?",
                      trailing: Transform.scale(
                        scale: .60,
                        child: Switch(
                          value:
                              state.property?.amenities?["ceilingFan"] ?? false,
                          onChanged: (val) {
                            notifier.updateAmenity('ceilingFan', val);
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
                      label: "${l10n.areTheFloorTiled}",
                      trailing: Transform.scale(
                        scale: .60,
                        child: Switch(
                          value:
                              state.property?.amenities?["tiledFloor"] ?? false,
                          onChanged: (val) {
                            notifier.updateAmenity('tiledFloor', val);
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
                onPressed: onPrevious,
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
                  '${l10n.back}',
                  style: const TextStyle(color: Colors.indigo),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  if (formKey.currentState!.validate()) {
                    onNext();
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
                  '${l10n.next}',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
