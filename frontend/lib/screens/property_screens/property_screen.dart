import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_controller.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/core/extensions.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/screens/property_screens/property_widgets/amenitie.dart';
import 'package:snaprent/screens/property_screens/property_widgets/house_rule.dart';
import 'package:snaprent/screens/property_screens/property_widgets/location_and_contact.dart';
import 'package:snaprent/core/providers/is_loading_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:snaprent/screens/property_screens/property_widgets/property_video_player.dart';
import 'package:snaprent/screens/property_screens/property_widgets/report_property_widget.dart';
import 'package:snaprent/screens/property_screens/property_widgets/review_widget.dart';

class PropertyScreen extends ConsumerStatefulWidget {
  final String propertyId;
  const PropertyScreen({super.key, required this.propertyId});

  @override
  ConsumerState<PropertyScreen> createState() => _PropertyScreenState();
}

class _PropertyScreenState extends ConsumerState<PropertyScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final notifier = ref.read(
        propertyControllerProvider(widget.propertyId).notifier,
      );

      await notifier.fetchProperty();
      await notifier.fetchReviews();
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
    final isLoading = ref.watch(isLoadingProvider);
    final propertyState = ref.watch(
      propertyControllerProvider(widget.propertyId),
    );
    final propertyData = propertyState.propertyData;

    final l10n = AppLocalizations.of(context)!;

    if (isLoading && propertyData == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (propertyData == null) {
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

    final images = List<String>.from(propertyData['images'] ?? []);
    final videos = List<String>.from(propertyData['videos'] ?? []);
    final combinedMedia = [
      ...images.map((url) => {'type': 'image', 'url': url}),
      ...videos.map((url) => {'type': 'video', 'url': url}),
    ];

    return Scaffold(
      body: Stack(
        children: [
          _buildMediaCarousel(combinedMedia),
          _buildDraggableSheet(propertyData),
        ],
      ),
    );
  }

  Widget _buildMediaCarousel(List<Map<String, String>> combinedMedia) {
    return Positioned.fill(
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: combinedMedia.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              final mediaItem = combinedMedia[index];
              final mediaType = mediaItem['type'];
              final mediaUrl = mediaItem['url']!;

              if (mediaType == 'video') {
                return VideoPlayerWithControls(videoUrl: mediaUrl);
              } else {
                return CachedNetworkImage(
                  imageUrl: mediaUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[300],
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[300],
                    child: const Center(
                      child: Icon(Icons.broken_image, size: 50),
                    ),
                  ),
                );
              }
            },
          ),

          // Navigation Arrows
          _buildArrowButton(Icons.arrow_back_ios, Alignment.centerLeft, () {
            if (_currentPage > 0) {
              _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
          }),
          _buildArrowButton(Icons.arrow_forward_ios, Alignment.centerRight, () {
            if (_currentPage < combinedMedia.length - 1) {
              _pageController.nextPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
          }),

          // Indicators
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                combinedMedia.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 12 : 8,
                  height: _currentPage == index ? 12 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? Colors.white
                        : Colors.white54,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArrowButton(
    IconData icon,
    Alignment alignment,
    VoidCallback onTap,
  ) {
    final isRTL = Directionality.of(context) == TextDirection.rtl;
    return Positioned.fill(
      child: Align(
        alignment: alignment,
        child: Transform.rotate(
          angle: isRTL ? math.pi : 0,
          child: IconButton(
            icon: Icon(icon, color: Colors.white, size: 30),
            onPressed: onTap,
          ),
        ),
      ),
    );
  }

  Widget _buildDraggableSheet(Map propertyData) {
    final amenities = propertyData['amenities'];
    final houseRules = propertyData['houseRules'];
    final rentAmount = propertyData['rentAmount'] ?? 0;
    final currency = propertyData['currency'] ?? '';
    final paymentFrequency = propertyData['paymentFrequency'] ?? '';
    final description = propertyData['description'] ?? '';
    final title = propertyData['title'] ?? '';
    final propertyType = propertyData['type'] ?? '';
    final roomSize = (propertyData['size'] ?? "0");
    final double rating = (propertyData["averageRating"] ?? 0.0).toDouble();

    return DraggableScrollableSheet(
      initialChildSize: 0.32,
      minChildSize: 0.25,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, -3),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSheetHandle(),
                _buildHeader(
                  propertyType,
                  rentAmount,
                  currency,
                  paymentFrequency,
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  style: const TextStyle(fontSize: 16, height: 1.4),
                ),
                const SizedBox(height: 20),
                _buildRoomSizeAndRating(roomSize, rating),
                if (amenities != null) const SizedBox(height: 30),
                if (amenities != null) _buildAmenities(amenities),
                if (houseRules != null) const Divider(height: 40),
                if (houseRules != null) _buildHouseRules(houseRules),
                if (houseRules != null) const Divider(height: 40),
                if (houseRules == null) const SizedBox(height: 20),
                if (propertyData['location'] != null &&
                    propertyData['contact'] != null)
                  buildLocationAndContact(propertyData, context),
                const SizedBox(height: 20),
                ReviewWidget(propertyId: widget.propertyId),
                const SizedBox(height: 30),
                ReportIconButton(
                  onSubmit: (reason) async {
                    await ref
                        .read(
                          propertyControllerProvider(
                            widget.propertyId,
                          ).notifier,
                        )
                        .addReport(reason);
                  },
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSheetHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 5,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.grey[400],
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildHeader(
    String propertyType,
    int rentAmount,
    String currency,
    String paymentFrequency,
  ) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            "${getLocalizedPropertyType(l10n, propertyType)}",
            style: const TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Text(
          '$currency ${formatNumber(rentAmount)} / ${getLocalizedPaymentFrequency(l10n, paymentFrequency)}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildRoomSizeAndRating(String roomSize, double rating) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.square_foot, size: 20, color: Colors.grey),
            const SizedBox(width: 4),
            Text('${roomSize.toSqm()}', style: const TextStyle(fontSize: 16)),
          ],
        ),
        Row(
          children: [
            ...List.generate(5, (index) {
              final starIndex = index + 1;

              if (rating >= starIndex) {
                // Full star
                return const Icon(Icons.star, color: Colors.amber, size: 20);
              } else if (rating + 0.5 >= starIndex) {
                // Half star
                return const Icon(
                  Icons.star_half,
                  color: Colors.amber,
                  size: 20,
                );
              } else {
                // Empty star
                return const Icon(
                  Icons.star_border,
                  color: Colors.amber,
                  size: 20,
                );
              }
            }),
            const SizedBox(width: 6),
            Text(
              rating.toStringAsFixed(1),
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAmenities(Map amenities) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${l10n.amenities}",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            if (amenities['kitchen'] != null)
              AmenityItem(
                icon: Icons.kitchen,
                label:
                    "${getLocalizedAmenityAccess(l10n, amenities['kitchen'])} ${l10n.kitchen}",
              ),
            if (amenities['furnished'] == true)
              AmenityItem(icon: Icons.chair, label: '${l10n.furnished}'),
            if (amenities['waterAvailable'] == true)
              AmenityItem(icon: Icons.water, label: '${l10n.water}'),
            if (amenities['electricity'] == true)
              AmenityItem(
                icon: Icons.electric_bolt,
                label: '${l10n.electricity}',
              ),
            if (amenities['internet'] == true)
              AmenityItem(icon: Icons.wifi, label: '${l10n.wiFi}'),
            if (amenities['parking'] == true)
              AmenityItem(icon: Icons.local_parking, label: '${l10n.parking}'),
            if (amenities['balcony'] == true)
              AmenityItem(icon: Icons.balcony, label: '${l10n.balcony}'),
            if (amenities['ceilingFan'] == true)
              AmenityItem(icon: Icons.toys, label: '${l10n.ceilingFan}'),
            if (amenities['tiledFloor'] == true)
              AmenityItem(icon: Icons.grid_on, label: '${l10n.tiledFloor}'),
            if (amenities['toilet'] != null)
              AmenityItem(
                icon: Icons.wc,
                label:
                    '${getLocalizedAmenityAccess(l10n, amenities['toilet'])} ${l10n.toilet}',
              ),
            if (amenities['bathroom'] != null)
              AmenityItem(
                icon: Icons.bathtub,
                label:
                    '${getLocalizedAmenityAccess(l10n, amenities['bathroom'].toString())} ${l10n.bathroom}',
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildHouseRules(Map houseRules) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${l10n.houseRules}",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            if (houseRules['smokingAllowed'] == true)
              HouseRuleItem(label: "${l10n.smokingAllowed}"),
            if (houseRules['petsAllowed'] == true)
              HouseRuleItem(label: "${l10n.petAllowed}"),
            if (houseRules['visitorsAllowed'] == true)
              HouseRuleItem(label: "${l10n.visitorsAllowed}"),
            if (houseRules['quietHours'] != null)
              HouseRuleItem(
                label: houseRules['quietHours'] == "No quiet hours"
                    ? "${l10n.noQuietHours}"
                    : houseRules['quietHours'].toString(),
              ),
          ],
        ),
      ],
    );
  }
}
