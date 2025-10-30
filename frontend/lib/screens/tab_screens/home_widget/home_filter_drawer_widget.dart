import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/home_controller.dart';
import 'package:snaprent/core/constant.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:snaprent/core/providers/location_provider.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class FilterDrawer extends ConsumerStatefulWidget {
  final List<String> cities;
  final String? initialSelectedLocation;
  final double? initialMaxRent;
  final String? initialPaymentFrequency;
  final String? initialToilet;
  final String? initialBathroom;
  final String? initialKitchen;
  final bool? initialWaterAvailable;
  final bool? initialElectricity;
  final bool? initialParking;

  const FilterDrawer({
    super.key,
    required this.cities,
    this.initialSelectedLocation,
    this.initialMaxRent,
    this.initialPaymentFrequency,
    this.initialToilet,
    this.initialBathroom,
    this.initialKitchen,
    this.initialWaterAvailable,
    this.initialElectricity,
    this.initialParking,
  });

  @override
  ConsumerState<FilterDrawer> createState() => FilterDrawerState();
}

class FilterDrawerState extends ConsumerState<FilterDrawer> {
  late String? _selectedLocation;
  late double? _maxRent;
  late String? _paymentFrequency;
  late String? _toilet;
  late String? _bathroom;
  late String? _kitchen;
  late bool? _waterAvailable;
  late bool? _electricity;
  late bool? _parking;

  @override
  void initState() {
    super.initState();
    setState(() {
      _selectedLocation = widget.initialSelectedLocation;
      _maxRent = widget.initialMaxRent;
      _paymentFrequency = widget.initialPaymentFrequency;
      _toilet = widget.initialToilet;
      _bathroom = widget.initialBathroom;
      _kitchen = widget.initialKitchen;
      _waterAvailable = widget.initialWaterAvailable;
      _electricity = widget.initialElectricity;
      _parking = widget.initialParking;
    });
  }

  void _applyFilters() {
    Navigator.of(context).pop({
      'selectedLocation': _selectedLocation,
      'maxRent': _maxRent,
      'paymentFrequency': _paymentFrequency,
      'toilet': _toilet,
      'bathroom': _bathroom,
      'kitchen': _kitchen,
      'waterAvailable': _waterAvailable,
      'electricity': _electricity,
      'parking': _parking,
    });
  }

  void _resetFilters() {
    Navigator.of(context).pop(null);
  }

  @override
  Widget build(BuildContext context) {
    final double bottomSafeArea = MediaQuery.of(context).padding.bottom;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${l10n.propertyFilter}",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.black54),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                bottom: bottomSafeArea > 0 ? bottomSafeArea + 20 : 0,
              ),
              children: [
                buildFilterDropdown(
                  "${l10n.cities}",
                  DropdownSearch<String>(
                    selectedItem: _selectedLocation,
                    items: (filter, infiniteScrollProps) => widget.cities,
                    onChanged: (String? value) {
                      setState(() {
                        _selectedLocation = value;
                      });
                    },
                    decoratorProps: DropDownDecoratorProps(
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        hintText: "${l10n.selectACity}",
                      ),
                    ),
                    popupProps: const PopupProps.menu(
                      showSearchBox:
                          true, // This enables the search functionality
                      fit: FlexFit.loose,
                      constraints: BoxConstraints(),
                    ),
                  ),
                ),
                _buildFilterSlider(
                  "${l10n.maxRent}",
                  _maxRent ?? 0,
                  (value) => setState(() => _maxRent = value),
                  min: 0,
                  max: 800000,
                  divisions: 1000,
                ),
                buildFilterDropdown(
                  "${l10n.paymentFrequency}",
                  DropdownButtonFormField<String>(
                    value: _paymentFrequency,
                    style: const TextStyle(color: Colors.black54),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                    ),
                    items: [
                      DropdownMenuItem(value: null, child: Text("${l10n.any}")),
                      DropdownMenuItem(
                        value: 'monthly',
                        child: Text("${l10n.monthly}"),
                      ),
                      DropdownMenuItem(
                        value: 'yearly',
                        child: Text("${l10n.yearly}"),
                      ),
                      DropdownMenuItem(
                        value: 'quarterly',
                        child: Text("${l10n.quarterly}"),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => _paymentFrequency = value),
                  ),
                ),
                buildFilterDropdown(
                  "${l10n.toilet}",
                  DropdownButtonFormField<String>(
                    value: _toilet,
                    style: const TextStyle(color: Colors.black54),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                    ),
                    items: [
                      DropdownMenuItem(value: null, child: Text("${l10n.any}")),
                      DropdownMenuItem(
                        value: 'private',
                        child: Text("${l10n.private}"),
                      ),
                      DropdownMenuItem(
                        value: 'shared',
                        child: Text("${l10n.shared}"),
                      ),
                    ],
                    onChanged: (value) => setState(() => _toilet = value),
                  ),
                ),
                buildFilterDropdown(
                  "${l10n.bathrooms}",
                  DropdownButtonFormField<String>(
                    value: _bathroom,
                    style: const TextStyle(color: Colors.black54),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                    ),
                    items: [
                      DropdownMenuItem(value: null, child: Text("${l10n.any}")),
                      DropdownMenuItem(
                        value: 'private',
                        child: Text("${l10n.private}"),
                      ),
                      DropdownMenuItem(
                        value: 'shared',
                        child: Text("${l10n.shared}"),
                      ),
                    ],
                    onChanged: (value) => setState(() => _bathroom = value),
                  ),
                ),
                buildFilterDropdown(
                  "${l10n.kitchen}",
                  DropdownButtonFormField<String>(
                    value: _kitchen,
                    style: const TextStyle(color: Colors.black54),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                    ),
                    items: [
                      DropdownMenuItem(value: null, child: Text("${l10n.any}")),
                      DropdownMenuItem(
                        value: 'private',
                        child: Text("${l10n.private}"),
                      ),
                      DropdownMenuItem(
                        value: 'shared',
                        child: Text("${l10n.shared}"),
                      ),
                    ],
                    onChanged: (value) => setState(() => _kitchen = value),
                  ),
                ),
                _buildFilterToggle(
                  "${l10n.waterAvailable}",
                  _waterAvailable,
                  (value) => setState(() => _waterAvailable = value),
                ),
                _buildFilterToggle(
                  "${l10n.electricity}",
                  _electricity,
                  (value) => setState(() => _electricity = value),
                ),
                _buildFilterToggle(
                  "${l10n.parking}",
                  _parking,
                  (value) => setState(() => _parking = value),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _applyFilters,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "${l10n.applyFilters}",
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _resetFilters,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "${l10n.reset}",
                    style: const TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterToggle(
    String title,
    bool? value,
    ValueChanged<bool?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.indigo,
            ),
          ),
          Transform.scale(
            scale: .75,
            child: Switch(
              value: value ?? false,
              onChanged: (val) => onChanged(val),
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
    );
  }

  Widget _buildFilterSlider(
    String title,
    double value,
    ValueChanged<double> onChanged, {
    double min = 0,
    double max = 100,
    int? divisions,
  }) {
    final country = ref.read(locationProvider).country;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
              Text(
                'Up to ${getCurrencySymbol(country.toString())} ${formatNumber(value.toInt())}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            padding: const EdgeInsets.only(top: 16, left: 8, right: 8),
            activeColor: Colors.indigo,
            inactiveColor: Colors.grey[300],
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

void showFilterDrawer(BuildContext context, WidgetRef ref) async {
  final controller = ref.read(homeControllerProvider.notifier);
  final state = ref.read(homeControllerProvider);
  final results = await showGeneralDialog(
    context: context,
    barrierLabel: "Filter Drawer",
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(0.4),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) {
      final double screenHeight = MediaQuery.of(context).size.height;
      final double screenWidth = MediaQuery.of(context).size.width;

      return Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            width: screenWidth,
            height: screenHeight,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(0),
                topRight: Radius.circular(0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: FilterDrawer(
              cities: state.cities,
              initialSelectedLocation: state.selectedLocation,
              initialMaxRent: state.maxRent,
              initialPaymentFrequency: state.paymentFrequency,
              initialToilet: state.toilet,
              initialBathroom: state.bathroom,
              initialKitchen: state.kitchen,
              initialWaterAvailable: state.waterAvailable,
              initialElectricity: state.electricity,
              initialParking: state.parking,
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, __, child) {
      return SlideTransition(
        position: Tween(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      );
    },
  );

  if (results != null) {
    final filterResults = results as Map<String, dynamic>;
    controller.setFilters(filterResults);
  } else {
    controller.setFilters({
      'selectedLocation': null,
      "maxRent": null,
      "paymentFrequency": null,
      "selectedPropertyType": null,
      "toilet": null,
      "bathroom": null,
      "kitchen": null,
      "waterAvailable": null,
      "electricity": null,
      "parking": null,
    });
  }
}
