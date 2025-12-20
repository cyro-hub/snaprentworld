import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_draft_controller.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyFinancialDetails extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyFinancialDetails({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyFinancialDetails> createState() =>
      _PropertyFinancialDetailsState();
}

class _PropertyFinancialDetailsState
    extends ConsumerState<PropertyFinancialDetails> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _amountController;
  late TextEditingController _securityDepositController;

  String? _selectedFrequency;
  bool _negotiable = false;

  final List<String> _frequencies = ["daily", "weekly", "monthly", "yearly"];

  @override
  void initState() {
    super.initState();

    final property = ref.read(propertyFormController).property;

    _amountController = TextEditingController(
      text: property?.amount.toString() ?? '',
    );

    _securityDepositController = TextEditingController(
      text: property?.securityDeposit.toString() ?? '',
    );

    _selectedFrequency = (_frequencies.contains(property?.paymentFrequency))
        ? property!.paymentFrequency
        : "daily";

    _negotiable = property?.negotiable ?? false;

    Future.microtask(() async {
      final notifier = ref.read(propertyFormController.notifier);

      notifier.updatePaymentFrequency("daily");
      notifier.updateNegotiable(false);
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _securityDepositController.dispose();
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

                    const Text(
                      "Financial Details",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),

                    const SizedBox(height: 20),

                    textField(
                      controller: _amountController,
                      label: "Amount",
                      keyboardType: TextInputType.number,
                      onChanged: (v) => notifier.updateAmount(v),
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Enter amount";

                        final value = int.tryParse(v);
                        if (value == null || value < 0) {
                          return "Enter a valid number";
                        }

                        notifier.updateAmount(value.toString());
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    dropdownField(
                      label: "Payment Frequency",
                      value: _selectedFrequency,
                      items: _frequencies
                          .map(
                            (f) => DropdownMenuItem(value: f, child: Text(f)),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() => _selectedFrequency = val);
                        notifier.updatePaymentFrequency(val);
                      },
                      validator: (v) =>
                          v == null ? "Select payment frequency" : null,
                    ),

                    const SizedBox(height: 20),

                    textField(
                      controller: _securityDepositController,
                      label: "Security Deposit",
                      keyboardType: TextInputType.number,
                      onChanged: (v) => notifier.updateSecurityDeposit(v),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return "Enter security deposit";
                        }

                        final value = int.tryParse(v);
                        if (value == null || value < 0) {
                          return "Enter a valid number";
                        }

                        notifier.updateSecurityDeposit(value.toString());
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Negotiable",
                          style: TextStyle(fontSize: 17),
                        ),
                        Transform.scale(
                          scale: .75,
                          child: Switch(
                            value: _negotiable,
                            onChanged: (v) {
                              setState(() => _negotiable = v);
                              notifier.updateNegotiable(v);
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
                  ],
                ),
              ),
            ),
          ),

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
                      data: draftNotifier.buildStep4Draft(state.property!),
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
