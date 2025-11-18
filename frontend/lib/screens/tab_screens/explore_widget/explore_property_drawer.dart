import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/explore_controller.dart';
import 'package:snaprent/core/extensions.dart';
import 'package:snaprent/core/models/property/property.dart';
import 'package:snaprent/core/routes_config/go_router.dart';
import 'package:snaprent/l10n/app_localizations.dart';

class ExploreDrawer extends ConsumerStatefulWidget {
  final String propertyId;

  const ExploreDrawer({super.key, required this.propertyId});

  @override
  ConsumerState<ExploreDrawer> createState() => _ExploreDrawerState();
}

class _ExploreDrawerState extends ConsumerState<ExploreDrawer> {
  Property? _property;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _fetchProperty();
  }

  Future<void> _fetchProperty() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    final exploreProperty = await ref
        .read(exploreControllerProvider.notifier)
        .fetchProperty(widget.propertyId);

    if (mounted) {
      setState(() {
        _property = exploreProperty;
        _isLoading = false;
        _hasError = exploreProperty == null;
      });
    }
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.indigo.shade50,
            child: Icon(icon, color: Colors.indigo.shade600, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white70, // Adjusted color for dark background
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white54, // Adjusted color for dark background
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screenHeight = MediaQuery.of(context).size.height;
    final drawerHeight = screenHeight * 0.75;

    return Container(
      height: drawerHeight,
      decoration: const BoxDecoration(
        color: Color.fromARGB(245, 11, 17, 23),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12.0,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[600], // Darker drag handle
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 4),

          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.indigo),
                  )
                : _hasError
                ? _buildErrorState(context, l10n)
                : _buildPropertyDetails(),
          ),
        ],
      ),
    );
  }

  /// Error state
  Widget _buildErrorState(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 12),
          Text(
            l10n.errorLoadingPropertyDetails,
            style: TextStyle(fontSize: 16, color: Colors.red),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: _fetchProperty,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }

  /// Success state
  Widget _buildPropertyDetails() {
    final property = _property!;
    final router = ref.read(goRouterProvider);
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Title & Rating ---
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  property.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                    color: Colors.white, // Adjusted color for dark background
                  ),
                ),
              ),
              if (property.averageRating != null && property.averageRating! > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.amber.shade600, Colors.orange.shade500],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star, color: Colors.white, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        property.averageRating!.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          propertyStatusDisplay(property.status),

          const SizedBox(height: 12),

          // --- Rent Details ---
          Text(
            "${property.amount ?? 'N/A'} ${property.currency ?? ''} / ${property.paymentFrequency ?? ''}",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors
                  .indigo
                  .shade300, // Adjusted indigo shade for dark contrast
            ),
          ),

          const Divider(height: 28, color: Colors.white12),

          // --- Quick Facts ---
          Text(
            l10n.detail,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.indigo.shade300,
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            decoration: BoxDecoration(
              color: const Color.fromARGB(
                255,
                17,
                27,
                36,
              ), // Slightly lighter dark background for the box
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                if (property.location != null)
                  _buildDetailItem(
                    Icons.location_on,
                    l10n.location,
                    "${property.location!.city}, ${property.location!.country}",
                  ),
                if (property.size != null && property.size!.isNotEmpty)
                  _buildDetailItem(
                    Icons.aspect_ratio,
                    l10n.size,
                    property.size!.toSqm(),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          if (property.description != null && property.description!.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aboutThisProperty,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo.shade300,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  property.description!,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
              ],
            ),

          const SizedBox(height: 20),

          // --- Metadata ---
          if (property.createdAt != null)
            Text(
              "${l10n.listedOn} ${property.createdAt!.toLocal().toString().split(' ').first}",
              style: const TextStyle(fontSize: 12, color: Colors.white38),
            ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                router.push('/property/${widget.propertyId}');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 5,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.visibility),
                  const SizedBox(width: 8),
                  Text(
                    l10n.view,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 60),
        ],
      ),
    );
  }
}

// Function to call the modal bottom sheet
void showExploreDrawer(BuildContext context, String propertyId) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) {
      return ExploreDrawer(propertyId: propertyId);
    },
  );
}

Widget propertyStatusDisplay(String status) => Row(
  children: [
    if (status == "available") ...[
      const Icon(Icons.check_circle_outline, color: Colors.green),
      const SizedBox(width: 8),
      const Text(
        "Available",
        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
      ),
    ] else if (status == "occupied") ...[
      const Icon(Icons.remove_circle_outline, color: Colors.red),
      const SizedBox(width: 8),
      const Text(
        "Occupied",
        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
      ),
    ] else if (status == "sold") ...[
      const Icon(Icons.sell_outlined, color: Colors.blue),
      const SizedBox(width: 8),
      const Text(
        "Sold",
        style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
      ),
    ] else if (status == "pending") ...[
      const Icon(Icons.pending_actions, color: Colors.orange),
      const SizedBox(width: 8),
      const Text(
        "Pending",
        style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
      ),
    ] else ...[
      const Icon(Icons.help_outline, color: Colors.grey),
      const SizedBox(width: 8),
      const Text(
        "Unknown",
        style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
      ),
    ],
  ],
);
