import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/countries.dart';
import 'package:snaprent/core/mock_data.dart';
import 'package:snaprent/l10n/app_localizations.dart';

const Map<String, Map<String, dynamic>> _featureMap = {
  // --- Amenities ---
  'toilet': {'name': 'Toilet', 'icon': Icons.wc},
  'bathroom': {'name': 'Bathroom', 'icon': Icons.bathtub},
  'kitchen': {'name': 'Kitchen', 'icon': Icons.kitchen},
  'meterType': {'name': 'Meter Type', 'icon': Icons.speed},
  'furnished': {'name': 'Furnished', 'icon': Icons.chair},
  'waterAvailable': {'name': 'Water Available', 'icon': Icons.water_drop},
  'electricity': {'name': 'Electricity', 'icon': Icons.lightbulb},
  'internet': {'name': 'Internet (WiFi)', 'icon': Icons.wifi},
  'parking': {'name': 'Parking', 'icon': Icons.local_parking},
  'balcony': {'name': 'Balcony', 'icon': Icons.balcony},
  'ceilingFan': {'name': 'Ceiling Fan', 'icon': Icons.mode_fan_off_rounded},
  'tiledFloor': {'name': 'Tiled Floor', 'icon': Icons.grid_on},

  // --- House Rules ---
  'smokingAllowed': {'name': 'Smoking Allowed', 'icon': Icons.smoking_rooms},
  'petsAllowed': {'name': 'Pets Allowed', 'icon': Icons.pets},
  'visitorsAllowed': {'name': 'Visitors Allowed', 'icon': Icons.group},
  'quietHours': {'name': 'Quiet Hours', 'icon': Icons.bedtime},
};

class UpdatePropertyDetails extends ConsumerStatefulWidget {
  const UpdatePropertyDetails({super.key});

  @override
  ConsumerState<UpdatePropertyDetails> createState() =>
      _UpdatePropertyDetailsState();
}

class _UpdatePropertyDetailsState extends ConsumerState<UpdatePropertyDetails> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void dispose() {
    _controllers.forEach((_, controller) => controller.dispose());
    super.dispose();
  }

  String safeDropdownValue(String? value, List<String> options) {
    if (value == null || value.isEmpty) return options.first;
    return options.firstWhere(
      (e) => e.toLowerCase() == value.toLowerCase(),
      orElse: () => options.first,
    );
  }

  void _updateField(dynamic notifier, String key, String value) {
    switch (key) {
      case "title":
        notifier.updateTitle(value);
        break;
      case "description":
        notifier.updateDescription(value);
        break;
      case "floorLevel":
        notifier.updateFloorLevel(value);
        break;
      case "size":
        notifier.updateSize(value);
        break;
      case "rentAmount":
        notifier.updateRentAmount(value);
        break;
      case "securityDeposit":
        notifier.updateSecurityDeposit(value);
        break;
      case "city":
        notifier.updateCity(value);
        break;
      case "block":
        notifier.updateBlock(value);
        break;
      case "street":
        notifier.updateStreet(value);
        break;
      case "landmark":
        notifier.updateLandmark(value);
        break;
      case "agentName":
        notifier.updateAgentName(value);
        break;
      case "phone":
        notifier.updatePhone(value);
        break;
      case "whatsapp":
        notifier.updateWhatsapp(value);
        break;
      default:
        break;
    }
  }

  Widget _buildFeatureSection({
    required IconData icon,
    required Map<String, dynamic> features,
    required dynamic notifier,
    required bool isAmenities,
  }) {
    final bool isLand =
        ref.watch(propertyFormController).property?.type?.toLowerCase() ==
        'land';

    if (isLand) return const SizedBox.shrink();

    final featureWidgets = features.entries.map((entry) {
      final key = entry.key;
      final value = entry.value;
      final feature = _featureMap[key];

      if (feature == null) return const SizedBox.shrink();

      final name = feature['name'] as String;
      final featureIcon = feature['icon'] as IconData;

      final updateFn = isAmenities
          ? (newValue) => notifier.updateAmenity(key, newValue)
          : (newValue) => notifier.updateHouseRule(key, newValue);

      if (value is bool) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(featureIcon, size: 20, color: Colors.indigo),
                  const SizedBox(width: 10),
                  Text(name, style: const TextStyle(fontSize: 16)),
                ],
              ),
              Transform.scale(
                scale: .75,
                child: Switch(
                  value: value,
                  onChanged: (newValue) => updateFn(newValue),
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
      } else if (value is String || value == null) {
        List<String> options = [];
        if (key == 'toilet' || key == 'bathroom' || key == 'kitchen') {
          options = ['private', 'shared'];
        } else if (key == 'meterType') {
          options = ['prepaid', 'postpaid'];
        } else if (key == 'quietHours') {
          options = [
            'No quiet hours',
            '10 PM - 7 AM',
            '11 PM - 8 AM',
            '10 PM - 5 AM',
            '9 PM - 6 AM',
          ];
        }

        final safeValue = options.contains(value?.toString())
            ? value?.toString()
            : options.first;

        return Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: name,
              prefixIcon: Icon(featureIcon, color: Colors.indigo),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: safeValue,
                isExpanded: true,
                items: options.map((String val) {
                  return DropdownMenuItem<String>(
                    value: val,
                    child: Text(
                      val.substring(0, 1).toUpperCase() + val.substring(1),
                    ),
                  );
                }).toList(),
                onChanged: updateFn,
              ),
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    }).toList();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [...featureWidgets],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertyFormController);
    final notifier = ref.read(propertyFormController.notifier);
    final property = state.property;

    final l10n = AppLocalizations.of(context)!;

    if (property == null) {
      return const Center(child: CircularProgressIndicator());
    }

    const paymentFrequencies = ["Monthly", "Quarterly", "Yearly"];
    final hideFieldsForLand = property.type?.toLowerCase() == "land";

    final fields = <String, dynamic>{
      "title": property.title,
      "description": property.description,
      "type": property.type,
      if (!hideFieldsForLand) "floorLevel": property.floorLevel?.toString(),
      "size": property.size,
      "rentAmount": property.rentAmount?.toString(),
      "securityDeposit": property.securityDeposit?.toString(),
      "country": property.country,
      "currency": property.currency,
      if (!hideFieldsForLand)
        "paymentFrequency": property.paymentFrequency ?? "Monthly",
      "city": property.city,
      "block": property.block,
      "street": property.street,
      "landmark": property.landmark,
      "agentName": property.agentName,
      "phone": property.phone,
      "whatsapp": property.whatsapp,
    };

    fields.forEach((key, value) {
      if (!_controllers.containsKey(key)) {
        _controllers[key] = TextEditingController(
          text: value?.toString() ?? "",
        );
      } else {
        final newValue = value?.toString() ?? "";
        if (_controllers[key]!.text != newValue) {
          _controllers[key]!.text = newValue;
          _controllers[key]!.selection = TextSelection.fromPosition(
            TextPosition(offset: _controllers[key]!.text.length),
          );
        }
      }
    });

    final uniqueCurrencies = countryCodes
        .fold<Map<String, Map<String, String?>>>({}, (map, country) {
          if (country["symbol"] != null) {
            map[country["symbol"]!] = country;
          }
          return map;
        })
        .values
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ...fields.entries.map((entry) {
            final key = entry.key;
            final controller = _controllers[key]!;

            Widget inputField;
            TextInputType keyboardType = TextInputType.text;
            List<TextInputFormatter>? formatters;

            if (key == "rentAmount" || key == "securityDeposit") {
              keyboardType = const TextInputType.numberWithOptions(
                decimal: true,
              );
              formatters = [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ];
            } else if (key == "floorLevel") {
              keyboardType = TextInputType.number;
              formatters = [FilteringTextInputFormatter.digitsOnly];
            } else if (key == "phone" || key == "whatsapp") {
              keyboardType = TextInputType.phone;
            }

            if (key == "type") {
              final options = propertyTypes
                  .map((t) => t["name"] as String)
                  .toList();
              final selectedType = safeDropdownValue(property.type, options);

              inputField = DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(border: InputBorder.none),
                items: propertyTypes.map((type) {
                  return DropdownMenuItem(
                    value: type["name"] as String,
                    child: Row(
                      children: [
                        Icon(type["icon"] as IconData, size: 18),
                        const SizedBox(width: 8),
                        Text(type["name"] as String),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    notifier.updateType(newValue);
                  }
                },
              );
            } else if (key == "country") {
              final options = countryCodes.map((c) => c["name"]!).toList();
              final selectedCountryName = safeDropdownValue(
                property.country,
                options,
              );

              inputField = DropdownButtonFormField<String>(
                value: selectedCountryName,
                decoration: const InputDecoration(border: InputBorder.none),
                items: countryCodes.map((country) {
                  return DropdownMenuItem(
                    value: country["name"],
                    child: Text(
                      "${country['name']} (${country['dial_code']})",
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    final selected = countryCodes.firstWhere(
                      (c) => c["name"] == newValue,
                      orElse: () => countryCodes.first,
                    );
                    notifier.updateCountry(selected["name"]!);
                    notifier.updateCurrency(selected["symbol"]!);
                  }
                },
              );
            } else if (key == "currency") {
              final options = uniqueCurrencies
                  .map((c) => c["symbol"]!)
                  .toList();
              final selectedCurrency = safeDropdownValue(
                property.currency,
                options,
              );

              inputField = DropdownButtonFormField<String>(
                value: selectedCurrency,
                decoration: const InputDecoration(border: InputBorder.none),
                items: uniqueCurrencies.map((country) {
                  return DropdownMenuItem(
                    value: country["symbol"],
                    child: Text(
                      "${country['currency']} (${country['symbol']})",
                    ),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) notifier.updateCurrency(newValue);
                },
              );
            } else if (key == "paymentFrequency") {
              final selectedFreq = safeDropdownValue(
                property.paymentFrequency,
                paymentFrequencies,
              );

              inputField = DropdownButtonFormField<String>(
                value: selectedFreq,
                decoration: const InputDecoration(border: InputBorder.none),
                items: paymentFrequencies
                    .map(
                      (freq) =>
                          DropdownMenuItem(value: freq, child: Text(freq)),
                    )
                    .toList(),
                onChanged: (newValue) {
                  if (newValue != null)
                    notifier.updatePaymentFrequency(newValue);
                },
              );
            } else {
              inputField = TextField(
                controller: controller,
                maxLines: key == "description" ? 5 : 1,
                keyboardType: keyboardType,
                inputFormatters: formatters,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  hintText:
                      "Enter ${key.replaceAll(RegExp(r'(?<!^)(?=[A-Z])'), ' ').toLowerCase()}",
                ),
                onChanged: (newValue) => _updateField(notifier, key, newValue),
              );
            }

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      key.replaceAll(RegExp(r'(?<!^)(?=[A-Z])'), ' '),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    inputField,
                  ],
                ),
              ),
            );
          }).toList(),

          _buildFeatureSection(
            icon: Icons.ac_unit,
            features: property.amenities ?? {},
            notifier: notifier,
            isAmenities: true,
          ),

          _buildFeatureSection(
            icon: Icons.gavel,
            features: property.houseRules ?? {},
            notifier: notifier,
            isAmenities: false,
          ),

          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              notifier.onSubmitPropertyUpdates();
            },
            child: Text(
              "${l10n.submit}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
