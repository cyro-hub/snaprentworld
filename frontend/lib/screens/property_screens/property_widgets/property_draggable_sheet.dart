import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/core/models/property/amenities.dart';
import 'package:snaprent/core/models/property/houseRules.dart';
import 'package:snaprent/core/models/property/property.dart';
import 'package:snaprent/l10n/app_localizations.dart';

class PropertyDraggableSheet extends ConsumerStatefulWidget {
  final Property property;
  const PropertyDraggableSheet({super.key, required this.property});

  @override
  ConsumerState<PropertyDraggableSheet> createState() =>
      _PropertyMediaCarouselScreenState();
}

class _PropertyMediaCarouselScreenState
    extends ConsumerState<PropertyDraggableSheet> {
  bool _isDescriptionExpanded = false;

  @override
  Widget build(BuildContext context) {
    final amenities = widget.property.amenities;
    final houseRules = widget.property.houseRules;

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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSheetHandle(),
                _buildHeader(widget.property),
                _buildRoomsAndSize(widget.property),
                if (amenities != null) _buildAmenities(amenities),
                if (houseRules != null) _buildHouseRules(houseRules),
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

  Widget _buildHeader(Property property) {
    final l10n = AppLocalizations.of(context)!;

    final type = property.type;
    final amount = property.amount;
    final currency = property.currency;
    final paymentFrequency = property.paymentFrequency ?? "daily";
    final subType = property.subType ?? "";
    final title = property.title;
    final description = property.description;
    final category = property.category;
    final rating = property.averageRating;

    final securityDeposit = property.securityDeposit;
    final negotiable = property.negotiable ?? false;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.indigo.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        getLocalizedPropertyType(l10n, type),
                        style: const TextStyle(
                          color: Colors.indigo,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      children: [
                        ...List.generate(5, (index) {
                          final starIndex = index + 1;
                          if (rating >= starIndex) {
                            return const Icon(
                              Icons.star,
                              size: 14,
                              color: Colors.amber,
                            );
                          } else if (rating + 0.5 >= starIndex) {
                            return const Icon(
                              Icons.star_half,
                              size: 14,
                              color: Colors.amber,
                            );
                          }
                          return const Icon(
                            Icons.star_border,
                            size: 14,
                            color: Colors.amber,
                          );
                        }),
                        const SizedBox(width: 6),
                        Text(
                          rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$currency ${formatNumber(amount)}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    getLocalizedPaymentFrequency(l10n, paymentFrequency),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 14),

          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),

          if (description.isNotEmpty) ...[
            const SizedBox(height: 6),

            GestureDetector(
              onTap: () {
                setState(() {
                  _isDescriptionExpanded = !_isDescriptionExpanded;
                });
              },
              child: AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: Text(
                  description,
                  maxLines: _isDescriptionExpanded ? null : 2,
                  overflow: _isDescriptionExpanded
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 4),

            InkWell(
              onTap: () {
                setState(() {
                  _isDescriptionExpanded = !_isDescriptionExpanded;
                });
              },
              child: Text(
                _isDescriptionExpanded ? 'Show less' : 'Read more',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.indigo,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (subType.isNotEmpty)
                _infoChip(subType, Icons.home_work_outlined),

              _infoChip(category, Icons.category_outlined),

              if (negotiable)
                _infoChip(
                  "negotiable",
                  Icons.handshake_outlined,
                  highlight: true,
                ),
            ],
          ),

          if (securityDeposit > 0) ...[
            const SizedBox(height: 6),
            _infoChip(
              'Security deposit: $currency ${formatNumber(securityDeposit)}',
              Icons.money,
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoChip(String text, IconData icon, {bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlight ? Colors.green.withOpacity(0.1) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: highlight ? Colors.green : Colors.grey.shade700,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: highlight ? Colors.green : Colors.grey.shade800,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomsAndSize(Property property) {
    final size = property.size;
    final bedrooms = property.bedrooms ?? 0;
    final bathrooms = property.bathrooms ?? 0;
    final livingRooms = property.livingRooms ?? 0;
    final balconies = property.balconies ?? 0;
    final floorLevel = property.floorLevel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),

        /// Specs grid
        Wrap(
          spacing: 20,
          runSpacing: 16,
          children: [
            _specCardItem(
              icon: Icons.square_foot_outlined,
              value: size,
              label: 'm²',
            ),

            if (bedrooms > 0)
              _specCardItem(
                icon: Icons.bed_outlined,
                value: bedrooms.toString(),
                label: 'Bedrooms',
              ),

            if (bathrooms > 0)
              _specCardItem(
                icon: Icons.bathtub_outlined,
                value: bathrooms.toString(),
                label: 'Bathrooms',
              ),

            if (livingRooms > 0)
              _specCardItem(
                icon: Icons.weekend_outlined,
                value: livingRooms.toString(),
                label: 'Living rooms',
              ),

            if (balconies > 0)
              _specCardItem(
                icon: Icons.balcony_outlined,
                value: balconies.toString(),
                label: 'Balconies',
              ),

            if (floorLevel != null)
              _specCardItem(
                icon: Icons.layers_outlined,
                value: floorLevel.toString(),
                label: 'Floor',
              ),
          ],
        ),
      ],
    );
  }

  Widget _specCardItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: Colors.indigo),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildAmenities(Amenities amenities) {
    final facilities = amenities.facilities;
    final essentials = amenities.essentials;
    final features = amenities.features;

    return Container(
      padding: const EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (facilities?.toilet == true)
                _amenityItem(Icons.wc_outlined, 'Toilet'),

              if (facilities?.kitchen == true)
                _amenityItem(Icons.kitchen_outlined, 'Kitchen'),

              if (facilities?.bathroom == true)
                _amenityItem(Icons.bathtub_outlined, 'Bathroom'),

              if (essentials?.electricity == true)
                _amenityItem(Icons.flash_on_outlined, 'Electricity'),

              if (essentials?.waterAvailable == true)
                _amenityItem(Icons.water_drop_outlined, 'Water'),

              if (essentials?.internet == true)
                _amenityItem(Icons.wifi_outlined, 'Internet'),

              if (essentials?.meterType != null)
                _amenityItem(Icons.speed_outlined, essentials!.meterType!),

              if (features?.parking == true)
                _amenityItem(Icons.local_parking_outlined, 'Parking'),

              if (features?.balcony == true)
                _amenityItem(Icons.balcony_outlined, 'Balcony'),

              if (features?.furnished == true)
                _amenityItem(Icons.chair_outlined, 'Furnished'),

              if (features?.tiledFloor == true)
                _amenityItem(Icons.grid_4x4_outlined, 'Tiled floor'),

              if (features?.ceilingFan == true)
                _amenityItem(Icons.toys_outlined, 'Ceiling fan'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _amenityItem(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.indigo),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHouseRules(HouseRules houseRules) {
    final l10n = AppLocalizations.of(context)!;

    final smokingAllowed = houseRules.smokingAllowed;
    final petsAllowed = houseRules.petsAllowed;
    final visitorsAllowed = houseRules.visitorsAllowed;
    final quietHours = houseRules.quietHours;

    return Container(
      padding: const EdgeInsets.all(0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _ruleItem(
                icon: Icons.smoking_rooms_outlined,
                label: l10n.smokingAllowed,
                allowed: smokingAllowed,
              ),

              _ruleItem(
                icon: Icons.pets_outlined,
                label: l10n.petAllowed,
                allowed: petsAllowed,
              ),

              _ruleItem(
                icon: Icons.groups_outlined,
                label: l10n.visitorsAllowed,
                allowed: visitorsAllowed,
              ),

              if (quietHours != null)
                _ruleItem(
                  icon: Icons.nightlight_outlined,
                  label: quietHours == "No quiet hours"
                      ? l10n.noQuietHours
                      : quietHours,
                  allowed: true,
                  isInfoOnly: true,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ruleItem({
    required IconData icon,
    required String label,
    required bool? allowed,
    bool isInfoOnly = false,
  }) {
    final isAllowed = allowed == true;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isInfoOnly
            ? Colors.grey.shade100
            : isAllowed
            ? Colors.green.withOpacity(0.08)
            : Colors.orange.shade200,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isInfoOnly
                ? icon
                : isAllowed
                ? Icons.check_circle_outline
                : Icons.cancel_outlined,
            size: 18,
            color: isInfoOnly
                ? Colors.orange.shade700
                : isAllowed
                ? Colors.indigo
                : Colors.grey.shade600,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
