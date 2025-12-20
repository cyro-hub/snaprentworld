import 'package:flutter/material.dart';

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.3), // transparent layer
      width: double.infinity,
      height: double.infinity,
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}
