import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:snaprent/core/controllers/property_draft_controller.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/providers/is_loading_provider.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:snaprent/core/providers/location_provider.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/l10n/app_localizations.dart';

class PropertyLocationCoordinatePage extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PropertyLocationCoordinatePage({
    required this.onNext,
    required this.onPrevious,
    super.key,
  });

  @override
  ConsumerState<PropertyLocationCoordinatePage> createState() =>
      _PropertyLocationCoordinatePageState();
}

class _PropertyLocationCoordinatePageState
    extends ConsumerState<PropertyLocationCoordinatePage> {
  GoogleMapController? _mapController;
  String? _mapStyle;
  bool _showNote = false;

  @override
  void initState() {
    super.initState();
    _loadMapStyle();
    ref.read(locationProvider.notifier).listenToServiceStatus();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _centerMapAndPinUser();
      setState(() => _showNote = true);
      Timer(const Duration(seconds: 6), () {
        if (mounted) setState(() => _showNote = false);
      });
    });
  }

  Future<void> _loadMapStyle() async {
    _mapStyle = await rootBundle.loadString('assets/map/map_style.json');
  }

  Future<void> _centerMapAndPinUser() async {
    try {
      ref.read(globalLoadingProvider.notifier).state = true;
      final notifier = ref.read(propertyFormController.notifier);

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final latLng = LatLng(position.latitude, position.longitude);

      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: latLng, zoom: 17),
        ),
      );

      notifier.updateCoordinates(position.latitude, position.longitude);
    } catch (e) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            "Could not get location. Please make suree your location is turn on.",
            type: SnackbarType.warning,
          );
    } finally {
      ref.read(globalLoadingProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertyFormController);

    final notifier = ref.read(propertyFormController.notifier);

    final l10n = AppLocalizations.of(context)!;

    final draftNotifier = ref.read(propertyDraftProvider.notifier);

    final CameraPosition initialCameraPosition = CameraPosition(
      target: LatLng(
        state.property?.location.coordinates[1] ?? 0.0,
        state.property?.location.coordinates[0] ?? 0.0,
      ),
      zoom: 15,
    );

    final Set<Marker> markers = {
      Marker(
        markerId: const MarkerId('propertyLocation'),
        position: LatLng(
          state.property?.location.coordinates[1] ?? 0.0,
          state.property?.location.coordinates[0] ?? 0.0,
        ),
      ),
    };

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: initialCameraPosition,
            markers: markers,
            onMapCreated: (GoogleMapController controller) async {
              _mapController = controller;
              if (_mapStyle != null) {
                await _mapController!.setMapStyle(_mapStyle!);
              }
              if (mounted) ref.read(isLoadingProvider.notifier).state = false;
            },
            onTap: (LatLng location) {
              notifier.updateCoordinates(location.latitude, location.longitude);
            },
            mapType: MapType.normal,
            myLocationEnabled: false,
            zoomControlsEnabled: false,
          ),

          if (_showNote)
            Positioned(
              top: 80,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(
                    255,
                    255,
                    255,
                    255,
                  ).withOpacity(0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "📝 ${l10n.pinTheMarkerToTheExactLocationOfTheProperty} or open your location and click the center button",
                  style: const TextStyle(color: Colors.black87),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          // Small IconButton to show/hide note
          Positioned(
            top: 30,
            left: 20,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: () {
                setState(() => _showNote = !_showNote);
                if (_showNote) {
                  Timer(const Duration(seconds: 6), () {
                    if (mounted) setState(() => _showNote = false);
                  });
                }
              },
              child: const Icon(
                Icons.info_outline,
                size: 20,
                color: Colors.indigo,
              ),
            ),
          ),

          // Custom center button
          Positioned(
            top: 30,
            right: 20,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: _centerMapAndPinUser,
              child: const Icon(
                Icons.my_location,
                size: 20,
                color: Colors.indigo,
              ),
            ),
          ),

          // Bottom buttons
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: widget.onPrevious,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 24,
                    ),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    '${l10n.back}',
                    style: const TextStyle(color: Colors.indigo),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await draftNotifier.saveDraft(
                      data: draftNotifier.buildStep5Draft(state.property!),
                    );

                    widget.onNext();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 24,
                    ),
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
          ),
        ],
      ),
    );
  }
}
