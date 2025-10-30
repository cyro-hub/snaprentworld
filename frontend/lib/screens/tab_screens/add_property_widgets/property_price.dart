import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyPricePage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyPricePage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyPricePage> createState() => _PropertyPricePageState();
}

class _PropertyPricePageState extends ConsumerState<PropertyPricePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _rentController;
  late final TextEditingController _securityController;

  @override
  void initState() {
    super.initState();
    final state = ref.read(propertyFormController);

    // Set default monthly if not set
    if (state.property?.paymentFrequency == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(propertyFormController.notifier)
            .updatePaymentFrequency('monthly');
      });
    }

    _rentController = TextEditingController(
      text: state.property?.rentAmount?.toString() ?? '',
    );
    _securityController = TextEditingController(
      text: state.property?.securityDeposit?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _rentController.dispose();
    _securityController.dispose();
    super.dispose();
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
                      "${l10n.tellUsThePriceOfTheProperty}",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    if (state.property?.type != "land")
                      const SizedBox(height: 20),
                    if (state.property?.type != "land")
                      dropdownField(
                        value: state.property?.paymentFrequency ?? 'monthly',
                        label: '${l10n.paymentFrequency}',
                        items: [
                          DropdownMenuItem(
                            value: 'monthly',
                            child: Text('${l10n.monthly}'),
                          ),
                          DropdownMenuItem(
                            value: 'quarterly',
                            child: Text('${l10n.quarterly}'),
                          ),
                          DropdownMenuItem(
                            value: 'yearly',
                            child: Text('${l10n.yearly}'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) notifier.updatePaymentFrequency(val);
                        },
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return '${l10n.selectPaymentFrequency}';
                          }
                          return null;
                        },
                      ),
                    const SizedBox(height: 20),
                    textField(
                      controller: _rentController,
                      label: "${l10n.price}",
                      hintText:
                          'e.g.,1000${getCurrencySymbol(state.property!.country.toString())}',
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.isEmpty) return '${l10n.enterPrice}';
                        final rent = double.tryParse(v);
                        if (rent == null) return 'Enter a valid number';
                        final security = double.tryParse(
                          _securityController.text,
                        );
                        if (security != null && rent < security) {
                          return 'Rent must be greater than or equal to security deposit';
                        }
                        notifier.updateRentAmount(v);
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    textField(
                      controller: _securityController,
                      label: "${l10n.securityDeposite}",
                      hintText:
                          'e.g., 300 ${getCurrencySymbol(state.property!.country.toString())}',
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.isEmpty)
                          return l10n.enterSecurityDeposite;
                        final security = double.tryParse(v);
                        if (security == null) return 'Enter a valid number';
                        final rent = double.tryParse(_rentController.text);
                        if (rent != null && security > rent) {
                          return 'Security deposit cannot exceed rent amount';
                        }
                        notifier.updateSecurityDeposit(v);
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
                onPressed: () {
                  widget.onPrevious;
                },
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
