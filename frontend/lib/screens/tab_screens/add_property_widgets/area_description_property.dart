import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/extensions.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class PropertyAreaDescriptionPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyAreaDescriptionPage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _PropertyAreaDescriptionPageState();
}

class _PropertyAreaDescriptionPageState
    extends ConsumerState<PropertyAreaDescriptionPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController streetController;
  late TextEditingController landmarkController;

  @override
  void initState() {
    super.initState();
    final property = ref.read(propertyFormController).property;

    streetController = TextEditingController(
      text: property?.street?.capitalize(),
    );
    landmarkController = TextEditingController(
      text: property?.landmark?.capitalize(),
    );
  }

  @override
  void dispose() {
    streetController.dispose();
    landmarkController.dispose();
    super.dispose();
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
                      "${l10n.describeToUsWhereThisPropertyIsLocatedWithTheStreet}",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),
                    textField(
                      controller: streetController,
                      label: "${l10n.street}",
                      hintText: '${l10n.streetExample}',
                      validator: (v) {
                        if (v == null || v.isEmpty || v.trim().isEmpty)
                          return '${l10n.enterStreet}';
                        notifier.updateStreet(v.capitalize());
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),
                    textField(
                      controller: landmarkController,
                      maxLines: 3,
                      label: "${l10n.landmark}",
                      hintText: '${l10n.landmarkExample}',
                      validator: (v) {
                        if (v == null || v.isEmpty || v.trim().isEmpty)
                          return '${l10n.enterLandmark}';
                        notifier.updateLandmark(v.capitalize());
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
