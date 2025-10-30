import 'package:flutter/material.dart';
import 'package:snaprent/l10n/app_localizations.dart';

typedef AdSkipCallback = void Function(int index);

Widget buildGatedReelWidget({
  required int index,
  required Function(int) onWatchAdPressed,
  required AdSkipCallback onSkipPressed,
  required BuildContext context,
}) {
  final l10n = AppLocalizations.of(context)!;

  return Container(
    color: Colors.black54,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.propertyAccessRestricted,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.watchShortAdToUnlockReels,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            // Use the correct callback
            onPressed: () => onWatchAdPressed(index),
            icon: const Icon(Icons.videocam),
            label: Text(
              l10n.watchAdAndContinue,
              style: const TextStyle(fontSize: 16),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // TextButton(
          //   // Use the skip callback
          //   onPressed: () => onSkipPressed(index),
          //   child: const Text(
          //     'Skip for now',
          //     style: TextStyle(
          //       color: Colors.white54,
          //       decoration: TextDecoration.underline,
          //     ),
          //   ),
          // ),
        ],
      ),
    ),
  );
}
