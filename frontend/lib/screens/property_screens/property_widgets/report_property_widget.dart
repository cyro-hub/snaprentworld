import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class ReportDialog extends ConsumerStatefulWidget {
  final void Function(String reason) onSubmit;

  const ReportDialog({Key? key, required this.onSubmit}) : super(key: key);

  @override
  ConsumerState<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends ConsumerState<ReportDialog> {
  final _reasonController = TextEditingController();
  bool isSubmitting = false;

  String? _validateReason(String value, AppLocalizations l10n) {
    final words = value.trim().split(RegExp(r'\s+'));
    if (value.trim().isEmpty) return '${l10n.pleaseEnterAReason}';
    if (words.length > 30) return '${l10n.reasonMustBeMax30Words}';
    return null;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppLocalizations l10n) async {
    final error = _validateReason(_reasonController.text, l10n);
    if (error != null) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(error, type: SnackbarType.error);
      return;
    }

    setState(() => isSubmitting = true);

    try {
      widget.onSubmit(_reasonController.text.trim());
      Navigator.of(context).pop();
      context.go("/home");
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.report, color: Colors.red),
          const SizedBox(width: 8),
          Text('${l10n.reportProperty}'),
        ],
      ),
      content: textField(
        controller: _reasonController,
        label: "${l10n.reason}",
        maxLines: 3,
        hintText: '${l10n.reasonExample}',
        validator: (value) => (value == null || value.trim().isEmpty)
            ? '${l10n.enterReason}'
            : null,
      ),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: isSubmitting
                  ? null
                  : () => Navigator.of(context).pop(),
              child: Text('${l10n.cancel}'),
            ),
            ElevatedButton(
              onPressed: () {
                isSubmitting ? null : _submit(l10n);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                isSubmitting ? '${l10n.submitting}' : '${l10n.submit}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ReportIconButton extends StatelessWidget {
  final void Function(String reason) onSubmit;

  const ReportIconButton({Key? key, required this.onSubmit}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        InkWell(
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => ReportDialog(onSubmit: onSubmit),
            );
          },
          child: Row(
            children: [
              const Icon(Icons.report, color: Colors.red),
              const SizedBox(width: 4),
              Text(
                '${l10n.report}',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
