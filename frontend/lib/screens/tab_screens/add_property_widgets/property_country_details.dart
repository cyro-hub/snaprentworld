import 'dart:async';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/countries.dart';
import 'package:snaprent/core/extensions.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyCountryDetailsPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyCountryDetailsPage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyCountryDetailsPage> createState() =>
      _PropertyCountryDetailsPageState();
}

class _PropertyCountryDetailsPageState
    extends ConsumerState<PropertyCountryDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final state = ref.read(propertyFormController);

    // If a country is already selected, fetch cities immediately
    Future.microtask(() {
      final country = state.property?.country;
      final city = state.property?.city ?? '';
      if (country != null && country.isNotEmpty) {
        _onCityChanged(city);
      }
    });
  }

  Future<void> _onCityChanged(String value) async {
    final notifier = ref.read(propertyFormController.notifier);
    notifier.updateCity(value.capitalize());

    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      final country = ref.read(propertyFormController).property?.country;
      if (country != null && country.isNotEmpty) {
        await notifier.fetchPlaces(country: country, search: value);
      }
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
                      "${l10n.canYouTellUsWhichCountryThePropertyIsLocated}",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- Country Dropdown ---
                    buildFilterDropdown(
                      "${l10n.country}",
                      DropdownSearch<String>(
                        selectedItem: state.property?.country,
                        items: (filter, _) =>
                            countryCodes.map((e) => e["name"]!).toList(),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return '${l10n.selectACountry}';
                          }
                          return null;
                        },
                        onChanged: (val) {
                          if (val != null) {
                            notifier.updateCountry(val);
                            // clear city in state only
                            notifier.updateCity('');
                            _onCityChanged('');
                          }
                        },
                        decoratorProps: DropDownDecoratorProps(
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Colors.indigo,
                                width: 2,
                              ),
                            ),
                            hintText: "${l10n.selectACountry}",
                          ),
                        ),
                        popupProps: const PopupProps.menu(
                          showSearchBox: true,
                          fit: FlexFit.loose,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- City Autocomplete ---
                    Autocomplete<String>(
                      initialValue: TextEditingValue(
                        text: state.property?.city ?? '',
                      ), // initial value
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        final allCities =
                            state.places?.map((e) => e.city).toList() ?? [];
                        if (textEditingValue.text.isEmpty) return allCities;
                        return allCities.where(
                          (city) => city.toLowerCase().contains(
                            textEditingValue.text.toLowerCase(),
                          ),
                        );
                      },
                      onSelected: (val) {
                        notifier.updateCity(val.capitalize());
                      },
                      fieldViewBuilder:
                          (
                            context,
                            textController,
                            focusNode,
                            onFieldSubmitted,
                          ) {
                            // use Autocomplete's controller
                            textController.text = state.property?.city ?? '';
                            textController
                                .selection = TextSelection.fromPosition(
                              TextPosition(offset: textController.text.length),
                            );
                            return TextFormField(
                              controller: textController,
                              focusNode: focusNode,
                              decoration: InputDecoration(
                                labelText: "${l10n.selectACity}",
                                hintText: '${l10n.cityExample}',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return '${l10n.enterCity}';
                                }
                                return null;
                              },
                              onChanged: (v) => _onCityChanged(v),
                            );
                          },
                      optionsViewBuilder: (context, onSelected, options) {
                        return Material(
                          elevation: 4,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (context, index) {
                              final option = options.elementAt(index);
                              return ListTile(
                                title: Text(option),
                                onTap: () => onSelected(option),
                              );
                            },
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 28),

                    // --- Block Input ---
                    textField(
                      controller: TextEditingController(
                        text: state.property?.block?.capitalize(),
                      ),
                      label: "${l10n.block}",
                      hintText: '${l10n.blockExample}',
                      validator: (v) {
                        if (v == null || v.isEmpty || v.trim().isEmpty) {
                          return '${l10n.enterBlockNumber}';
                        }
                        notifier.updateBlock(v.capitalize());
                        return null;
                      },
                      // onChanged: (v) => notifier.updateBlock(v.capitalize()),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // --- Navigation Buttons ---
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
                  '${l10n.back}',
                  style: const TextStyle(color: Colors.indigo),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  FocusScope.of(context).unfocus(); // hide keyboard
                  if (_formKey.currentState!.validate()) {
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
                  '${l10n.next}',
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
