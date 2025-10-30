import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/providers/language_provider.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyContactPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyContactPage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyContactPage> createState() =>
      _PropertyContactPageState();
}

class _PropertyContactPageState extends ConsumerState<PropertyContactPage> {
  Timer? _debounce;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _agentNameController;
  late TextEditingController _phoneController;
  late TextEditingController _whatsappController;

  @override
  void initState() {
    super.initState();
    final property = ref.read(propertyFormController).property;

    _agentNameController = TextEditingController(
      text: property?.agentName ?? '',
    );
    _phoneController = TextEditingController(text: property?.phone ?? '');
    _whatsappController = TextEditingController(text: property?.whatsapp ?? '');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _agentNameController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  void _onChangedDebounced({
    required String value,
    required Function(String) updateFunction,
  }) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      updateFunction(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(propertyFormController.notifier);
    final lang = ref.read(languageProvider.notifier).getLang();
    final state = ref.watch(propertyFormController);
    final isLoading = state.isLoading;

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
                      l10n.fillInTheDetailsOfTheAgentInChargeOfTheProperty,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Agent Name
                    textField(
                      controller: _agentNameController,
                      label: l10n.agentName,
                      hintText: l10n.agentNameExample,
                      onChanged: (v) => _onChangedDebounced(
                        value: v,
                        updateFunction: notifier.updateAgentName,
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty || v.trim().isEmpty)
                          return l10n.enterAgentName;
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    // Phone Number
                    phoneField(
                      controller: _phoneController,
                      label: l10n.phone,
                      keyboardType: TextInputType.number,
                      lang: lang,
                      onChanged: (phoneNumber) => _onChangedDebounced(
                        value: phoneNumber.completeNumber,
                        updateFunction: notifier.updatePhone,
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty || v.trim().isEmpty)
                          return l10n.enterPhone;
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    // Whatsapp Number
                    phoneField(
                      controller: _whatsappController,
                      label: l10n.whatsapp,
                      keyboardType: TextInputType.number,
                      lang: lang,
                      onChanged: (phoneNumber) => _onChangedDebounced(
                        value: phoneNumber.completeNumber,
                        updateFunction: notifier.updateWhatsapp,
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty || v.trim().isEmpty)
                          return l10n.enterWhatsapp;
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
                onPressed: isLoading
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();

                        if (_formKey.currentState?.validate() ?? false) {
                          notifier.onSubmit(widget.onNext);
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
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text(
                        l10n.submit,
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
