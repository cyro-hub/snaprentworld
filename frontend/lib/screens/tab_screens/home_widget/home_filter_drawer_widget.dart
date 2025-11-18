import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/home_controller.dart';
import 'package:snaprent/core/models/home_state/property_filter.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/btn_widgets/primary_btn.dart';
import 'package:snaprent/widgets/btn_widgets/secondary_btn.dart';
import 'package:snaprent/widgets/input_widget.dart';

class FilterDrawer extends ConsumerStatefulWidget {
  final List<String> cities;
  final PropertyFilter initialFilter;

  const FilterDrawer({
    Key? key,
    required this.cities,
    required this.initialFilter,
  }) : super(key: key);

  @override
  ConsumerState<FilterDrawer> createState() => _FilterDrawerState();
}

class _FilterDrawerState extends ConsumerState<FilterDrawer> {
  late PropertyFilter _filter;

  // Static lists for various dropdowns
  static const List<String> _propertyTypes = ['rent', 'sale'];
  static const List<String> _paymentFrequencies = [
    'daily',
    'weekly',
    'monthly',
    'yearly',
  ];
  static const List<String> _meterTypes = ['Prepaid', 'Postpaid'];

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  void _applyFilters() {
    final notifier = ref.read(homeControllerProvider.notifier);
    notifier.setFilters(_filter);
    Navigator.of(context).pop(_filter);
  }

  void _resetFilters() {
    final notifier = ref.read(homeControllerProvider.notifier);
    notifier.setFilters(const PropertyFilter());
    Navigator.of(context).pop();
  }

  Widget _buildNumberInput({
    required String label,
    required int? currentValue,
    required Function(int?) onUpdate,
    int? max,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          Row(
            children: [
              // Minus button
              IconButton(
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.indigo,
                ),
                onPressed: currentValue != null && currentValue! > 0
                    ? () => onUpdate(currentValue! - 1)
                    : null,
              ),
              // Display current value or "Any"
              SizedBox(
                width: 40,
                child: Text(
                  currentValue != null && currentValue! > 0
                      ? currentValue!.toString()
                      : 'Any',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
              ),
              // Plus button
              IconButton(
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: Colors.indigo,
                ),
                onPressed:
                    max == null || currentValue == null || currentValue! < max
                    ? () => onUpdate((currentValue ?? 0) + 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required bool? currentValue,
    required Function(bool) onUpdate,
  }) {
    return Padding(
      padding: const EdgeInsets.all(0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          Transform.scale(
            scale: .75,
            child: Switch(
              value: currentValue ?? false,
              onChanged: (val) => onUpdate(val),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomSafeArea = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: const EdgeInsets.only(top: 32, left: 16, right: 16, bottom: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(0),
        ),
      ),
      child: Column(
        children: [
          // 1. Header & Close Button
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 2. Filter Content (Scrollable)
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(bottom: bottomSafeArea + 20),
              children: [
                buildFilterDropdown(
                  "${l10n.cities}",
                  DropdownSearch<String>(
                    selectedItem: _filter.selectedCity,
                    items: (filter, infiniteScrollProps) => widget.cities,
                    onChanged: (String? value) {
                      setState(() {
                        _filter = _filter.copyWith(selectedCity: value);
                      });
                    },
                    decoratorProps: DropDownDecoratorProps(
                      decoration: InputDecoration(
                        hintText: "${l10n.selectACity}",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        isDense: true,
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
                const SizedBox(height: 16),

                buildFilterDropdown(
                  "${_filter.category == "rent"
                      ? "Rent"
                      : _filter.category == "sale"
                      ? "Sale"
                      : ""} Price",
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Set your preferred rent range",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          // 🏷️ Currency Label
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Text(
                              _filter.currency ??
                                  "KWD", // or whatever your default currency is
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          const SizedBox(width: 12),

                          // 🧮 Min Rent Input
                          Expanded(
                            child: TextField(
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: "Min Rent",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                isDense: true,
                              ),
                              onChanged: (value) {
                                final parsed = double.tryParse(value);
                                setState(() {
                                  _filter = _filter.copyWith(
                                    minRent: parsed ?? 0,
                                  );
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),

                          // 🧮 Max Rent Input
                          Expanded(
                            child: TextField(
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: "Max Rent",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                isDense: true,
                              ),
                              onChanged: (value) {
                                final parsed = double.tryParse(value);

                                setState(() {
                                  if (parsed != null &&
                                      (_filter.minRent == null ||
                                          parsed >= _filter.minRent!)) {
                                    _filter = _filter.copyWith(maxRent: parsed);
                                  }
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),
                // Payment Frequency dropdown
                buildFilterDropdown(
                  "Payment Frequency",
                  DropdownButtonFormField<String>(
                    value: _filter.paymentFrequency,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      isDense: true,
                    ),
                    items: [
                      DropdownMenuItem(value: null, child: Text(l10n.any)),
                      ..._paymentFrequencies.map(
                        (e) => DropdownMenuItem(value: e, child: Text(e)),
                      ),
                    ],
                    onChanged: (value) => setState(
                      () => _filter = _filter.copyWith(paymentFrequency: value),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Negotiable switch
                _buildSwitchTile(
                  title: 'Negotiable',
                  currentValue: _filter.negotiable,
                  onUpdate: (val) => setState(
                    () => _filter = _filter.copyWith(negotiable: val),
                  ),
                ),

                const SizedBox(height: 16),

                buildFilterDropdown(
                  'Category',
                  DropdownButtonFormField<String>(
                    value: _filter.category, // Using category for simplicity
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      isDense: true,
                    ),
                    items: [
                      DropdownMenuItem(value: null, child: Text(l10n.any)),
                      ..._propertyTypes.map(
                        (e) => DropdownMenuItem(value: e, child: Text(e)),
                      ),
                    ],
                    onChanged: (value) => setState(
                      () => _filter = _filter.copyWith(category: value),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Year Built input
                buildFilterDropdown(
                  "Year Built",
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: DropdownButtonFormField<int>(
                      value: _filter.yearBuilt,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        isDense: true,
                      ),
                      hint: const Text("Select Year Built"),
                      items:
                          List.generate(
                            51,
                            (index) => DateTime.now().year - index,
                          ).map((year) {
                            return DropdownMenuItem<int>(
                              value: year,
                              child: Text(year.toString()),
                            );
                          }).toList(),
                      onChanged: (year) {
                        setState(() {
                          _filter = _filter.copyWith(yearBuilt: year);
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // --- Room Details ---
                _buildNumberInput(
                  label: "bedrooms",
                  currentValue: _filter.bedrooms,
                  onUpdate: (val) =>
                      setState(() => _filter = _filter.copyWith(bedrooms: val)),
                ),
                _buildNumberInput(
                  label: l10n.bathrooms,
                  currentValue: _filter.bathrooms,
                  onUpdate: (val) => setState(
                    () => _filter = _filter.copyWith(bathrooms: val),
                  ),
                ),
                _buildNumberInput(
                  label: 'living rooms',
                  currentValue: _filter.livingRooms,
                  onUpdate: (val) => setState(
                    () => _filter = _filter.copyWith(livingRooms: val),
                  ),
                ),
                _buildNumberInput(
                  label: "balconies",
                  currentValue: _filter.balconies,
                  onUpdate: (val) => setState(
                    () => _filter = _filter.copyWith(balconies: val),
                  ),
                ),

                const SizedBox(height: 16),

                // Floor Level input
                buildFilterDropdown(
                  "Floor Level",
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: DropdownButtonFormField<int>(
                      value: _filter.floorLevel,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        isDense: true,
                      ),
                      hint: const Text("Select Floor Level"),
                      items:
                          List.generate(
                            151,
                            (index) => index, // Floors 0 to 50
                          ).map((floor) {
                            return DropdownMenuItem<int>(
                              value: floor,
                              child: Text(
                                floor == 0 ? "Ground Floor" : "Floor $floor",
                              ),
                            );
                          }).toList(),
                      onChanged: (floor) {
                        setState(() {
                          _filter = _filter.copyWith(floorLevel: floor);
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // --- Utility & Amenities ---
                _buildSectionHeader(l10n.amenities),
                Wrap(
                  spacing: 16.0,
                  runSpacing: 0.0,
                  children: [
                    _buildSwitchTile(
                      title: l10n.furnished,
                      currentValue: _filter.furnished,
                      onUpdate: (val) => setState(
                        () => _filter = _filter.copyWith(furnished: val),
                      ),
                    ),
                    _buildSwitchTile(
                      title: l10n.parking,
                      currentValue: _filter.parking,
                      onUpdate: (val) => setState(
                        () => _filter = _filter.copyWith(parking: val),
                      ),
                    ),
                    _buildSwitchTile(
                      title: "internet",
                      currentValue: _filter.internet,
                      onUpdate: (val) => setState(
                        () => _filter = _filter.copyWith(internet: val),
                      ),
                    ),
                    _buildSwitchTile(
                      title: "air conditioning",
                      currentValue: _filter.airConditioning,
                      onUpdate: (val) => setState(
                        () => _filter = _filter.copyWith(airConditioning: val),
                      ),
                    ),
                    _buildSwitchTile(
                      title: l10n.balcony,
                      currentValue: _filter.balcony,
                      onUpdate: (val) => setState(
                        () => _filter = _filter.copyWith(balcony: val),
                      ),
                    ),
                    _buildSwitchTile(
                      title: l10n.ceilingFan,
                      currentValue: _filter.ceilingFan,
                      onUpdate: (val) => setState(
                        () => _filter = _filter.copyWith(ceilingFan: val),
                      ),
                    ),
                    _buildSwitchTile(
                      title: l10n.tiledFloor,
                      currentValue: _filter.tiledFloor,
                      onUpdate: (val) => setState(
                        () => _filter = _filter.copyWith(tiledFloor: val),
                      ),
                    ),
                    _buildSwitchTile(
                      title: l10n.waterAvailable,
                      currentValue: _filter.waterAvailable,
                      onUpdate: (val) => setState(
                        () => _filter = _filter.copyWith(waterAvailable: val),
                      ),
                    ),
                    _buildSwitchTile(
                      title: l10n.electricity,
                      currentValue: _filter.electricity,
                      onUpdate: (val) => setState(
                        () => _filter = _filter.copyWith(electricity: val),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Meter Type dropdown
                buildFilterDropdown(
                  l10n.meterType,

                  DropdownButtonFormField<String>(
                    value: _filter.meterType,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      isDense: true,
                    ),
                    items: [
                      DropdownMenuItem(value: null, child: Text(l10n.any)),
                      ..._meterTypes.map(
                        (e) => DropdownMenuItem(value: e, child: Text(e)),
                      ),
                    ],
                    onChanged: (value) => setState(
                      () => _filter = _filter.copyWith(meterType: value),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // --- Date & Sort ---
                buildFilterDropdown(
                  "Sort By",
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: DropdownButtonFormField<String>(
                      value: _filter.sortBy,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        isDense: true,
                      ),
                      hint: const Text("Select Sort Option"),
                      items: const [
                        DropdownMenuItem(
                          value: "oldest",
                          child: Text("Oldest"),
                        ),
                        DropdownMenuItem(
                          value: "newest",
                          child: Text("Newest"),
                        ),
                        DropdownMenuItem(
                          value: "price_asc",
                          child: Text("Price: Low to High"),
                        ),
                        DropdownMenuItem(
                          value: "price_desc",
                          child: Text("Price: High to Low"),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _filter = _filter.copyWith(sortBy: value);
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. Footer Buttons
          Padding(
            padding: EdgeInsets.only(bottom: bottomSafeArea),
            child: Column(
              children: [
                PrimaryBtn(onPressed: _applyFilters, text: l10n.applyFilters),
                const SizedBox(height: 8),
                SecondaryButton(text: l10n.reset, onPressed: _resetFilters),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget for section headers
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }
}

void showFilterDrawer(BuildContext context, WidgetRef ref) {
  final state = ref.watch(homeControllerProvider);

  showGeneralDialog(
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
              initialFilter: state.filter,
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
}
