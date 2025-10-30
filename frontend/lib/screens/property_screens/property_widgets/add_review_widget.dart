import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

class AddReviewWidget extends ConsumerStatefulWidget {
  final void Function(String comment, int stars) addReview;

  const AddReviewWidget({Key? key, required this.addReview}) : super(key: key);

  @override
  ConsumerState<AddReviewWidget> createState() => _AddReviewWidgetState();
}

class _AddReviewWidgetState extends ConsumerState<AddReviewWidget> {
  final _commentController = TextEditingController();
  int _selectedStars = 0;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _commentController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_selectedStars == 0 || _commentController.text.trim().isEmpty) return;

    setState(() => isLoading = true);

    try {
      widget.addReview(_commentController.text.trim(), _selectedStars);

      _commentController.clear();
      setState(() => _selectedStars = 0);
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isButtonEnabled =
        _selectedStars > 0 &&
        _commentController.text.trim().isNotEmpty &&
        !isLoading;

    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${l10n.addYourReview}',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(5, (index) {
            return IconButton(
              icon: Icon(
                index < _selectedStars ? Icons.star : Icons.star_border,
                color: Colors.amber,
              ),
              onPressed: () {
                setState(() => _selectedStars = index + 1);
              },
            );
          }),
        ),
        const SizedBox(height: 10),
        textField(
          controller: _commentController,
          label: "${l10n.comment}",
          maxLines: 3,
          hintText: '${l10n.commentExample}',
          validator: (value) => (value == null || value.trim().isEmpty)
              ? '${l10n.enterComment}'
              : null,
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isButtonEnabled ? _submitReview : null,
            style: ButtonStyle(
              backgroundColor: MaterialStateProperty.resolveWith<Color>((
                states,
              ) {
                if (states.contains(MaterialState.disabled)) {
                  return Colors.indigo.shade200; // lighter color when disabled
                }
                return Colors.indigo; // normal color
              }),
              padding: MaterialStateProperty.all(
                const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              ),
              shape: MaterialStateProperty.all(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            child: Text(
              isLoading ? "${l10n.submitting}" : "${l10n.submitReview}",
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
