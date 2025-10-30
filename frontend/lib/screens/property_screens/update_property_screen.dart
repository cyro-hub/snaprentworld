import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/screens/property_screens/update_property_widgets/update_property_details.dart';

class UpdatePropertyScreen extends ConsumerStatefulWidget {
  final String propertyId;
  const UpdatePropertyScreen({required this.propertyId, super.key});

  @override
  ConsumerState<UpdatePropertyScreen> createState() =>
      _UpdatePropertyScreenState();
}

class _UpdatePropertyScreenState extends ConsumerState<UpdatePropertyScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref
          .read(propertyFormController.notifier)
          .fetchProperty(widget.propertyId);
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertyFormController);
    final isLoading = state.isLoading;

    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    
    return const Scaffold(body: SafeArea(child: UpdatePropertyDetails()));
  }
}
