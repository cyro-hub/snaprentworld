import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/screens/property_screens/property_widgets/property_draggable_sheet.dart';
import 'package:snaprent/screens/property_screens/property_widgets/property_media_carousel.dart';

class PropertyScreen extends ConsumerStatefulWidget {
  final String propertyId;
  const PropertyScreen({super.key, required this.propertyId});

  @override
  ConsumerState<PropertyScreen> createState() => _PropertyScreenState();
}

class _PropertyScreenState extends ConsumerState<PropertyScreen> {
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final notifier = ref.read(
        propertyControllerProvider(widget.propertyId).notifier,
      );

      await notifier.fetchProperty();
      // await notifier.fetchReviews();
      await notifier.addViews();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertyControllerProvider(widget.propertyId));

    final property = state.property;

    final l10n = AppLocalizations.of(context)!;

    if (property == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("${l10n.failedToLoadPropertyData}"),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => ref
                    .read(
                      propertyControllerProvider(widget.propertyId).notifier,
                    )
                    .fetchProperty(),
                child: Text("${l10n.retry}"),
              ),
            ],
          ),
        ),
      );
    }

    final combinedMedia = [
      ...property.images.map((url) => {'type': 'image', 'url': url}),
      ...property.videos.map((url) => {'type': 'video', 'url': url}),
    ];

    return Scaffold(
      body: Stack(
        children: [
          PropertyMediaCarousel(combinedMedia: combinedMedia),
          PropertyDraggableSheet(property: property),
        ],
      ),
    );
  }
}
