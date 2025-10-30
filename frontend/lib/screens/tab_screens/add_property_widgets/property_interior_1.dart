import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyInterior1Page extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyInterior1Page({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyInterior1Page> createState() =>
      _PropertyInterior1PageState();
}

class _PropertyInterior1PageState extends ConsumerState<PropertyInterior1Page> {
  final _formKey = GlobalKey<FormState>();

  String? _toilet;
  String? _bathroom;
  String? _kitchen;
  String? _meterType;

  final List<String> _toiletOptions = ['private', 'shared'];
  final List<String> _bathroomOptions = ['private', 'shared'];
  final List<String> _kitchenOptions = ['private', 'shared'];
  final List<String> _meterTypeOptions = ['prepaid', 'postpaid'];

  @override
  void initState() {
    super.initState();
    final property = ref.read(propertyFormController).property;

    _toilet = property?.amenities?['toilet'] ?? _toiletOptions.first;
    _bathroom = property?.amenities?['bathroom'] ?? _bathroomOptions.first;
    _kitchen = property?.amenities?['kitchen'] ?? _kitchenOptions.first;
    _meterType = property?.amenities?['meterType'] ?? _meterTypeOptions.first;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(propertyFormController.notifier);
      notifier.updateAmenity("toilet", _toilet!);
      notifier.updateAmenity("bathroom", _bathroom!);
      notifier.updateAmenity("kitchen", _kitchen!);
      notifier.updateAmenity("meterType", _meterType!);
    });
  }

  @override
  Widget build(BuildContext context) {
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
                      l10n.tellUsAboutTheBasicAmenitiesOfTheProperty,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 30),
                    dropdownField(
                      value: _toilet,
                      label: l10n.toiletType,
                      items: _toiletOptions
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(
                                e == 'private' ? l10n.private : l10n.shared,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _toilet = val);
                          notifier.updateAmenity("toilet", val);
                        }
                      },
                      validator: (v) =>
                          v == null || v.isEmpty ? l10n.selectToiletType : null,
                    ),
                    const SizedBox(height: 30),
                    dropdownField(
                      value: _bathroom,
                      label: l10n.bathroomType,
                      items: _bathroomOptions
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(
                                e == 'private' ? l10n.private : l10n.shared,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _bathroom = val);
                          notifier.updateAmenity("bathroom", val);
                        }
                      },
                      validator: (v) => v == null || v.isEmpty
                          ? l10n.selectBathroomType
                          : null,
                    ),
                    const SizedBox(height: 30),
                    dropdownField(
                      value: _kitchen,
                      label: l10n.kitchenType,
                      items: _kitchenOptions
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(
                                e == 'private' ? l10n.private : l10n.shared,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _kitchen = val);
                          notifier.updateAmenity("kitchen", val);
                        }
                      },
                      validator: (v) => v == null || v.isEmpty
                          ? l10n.selectKitchenType
                          : null,
                    ),
                    const SizedBox(height: 30),
                    dropdownField(
                      value: _meterType,
                      label: l10n.meterType,
                      items: _meterTypeOptions
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(
                                e == 'prepaid' ? l10n.prepaid : l10n.postpaid,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _meterType = val);
                          notifier.updateAmenity("meterType", val);
                        }
                      },
                      validator: (v) =>
                          v == null || v.isEmpty ? l10n.selectMeterType : null,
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
