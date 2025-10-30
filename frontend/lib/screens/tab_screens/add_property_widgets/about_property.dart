import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class AboutPropertyPage extends ConsumerStatefulWidget {
  final VoidCallback onNext;

  const AboutPropertyPage({required this.onNext, super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _AboutPropertyPageState();
}

class _AboutPropertyPageState extends ConsumerState<AboutPropertyPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController titleController;
  late TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(propertyFormController.notifier).init();
    });
    final property = ref.read(propertyFormController).property;

    titleController = TextEditingController(text: property?.title);
    descriptionController = TextEditingController(text: property?.description);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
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
                      "${l10n.whatsTheTitleOfYourListing}",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),
                    textField(
                      controller: titleController,
                      label: "${l10n.title}",
                      hintText: '${l10n.titleExample}',
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return '${l10n.enterTitle}';
                        }
                        notifier.updateTitle(value);
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),
                    Text(
                      "${l10n.tellUsMoreAboutIt}",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 20),
                    textField(
                      controller: descriptionController,
                      label: "${l10n.description}",
                      maxLines: 4,
                      hintText: '${l10n.descriptionExample}',
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return '${l10n.enterDescription}';
                        }
                        notifier.updateDescription(value);
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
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
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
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
    );
  }
}
