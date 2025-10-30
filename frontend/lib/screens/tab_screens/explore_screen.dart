import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:snaprent/core/controllers/explore_controller.dart';
import 'package:snaprent/core/controllers/home_controller.dart';
import 'package:snaprent/core/providers/location_provider.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:snaprent/screens/tab_screens/explore_widget/Search_and_filter_bar.dart';
import 'package:snaprent/screens/tab_screens/explore_widget/explore_property_drawer.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  GoogleMapController? _mapController;
  String? _mapStyle;
  LatLng _mapCenter = const LatLng(4.0511, 9.7679);

  bool _hasAnimatedToData = false;

  @override
  void initState() {
    super.initState();
    rootBundle.loadString('assets/map/map_style.json').then((string) {
      _mapStyle = string;
    });

    final onMarkerTap = (String propertyId) => _onMarkerTap(ref, propertyId);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userLocation = ref.read(locationProvider);
      final exploreController = ref.read(exploreControllerProvider.notifier);
      final homeState = ref.read(homeControllerProvider);

      if (homeState.properties.isNotEmpty) {
        final firstProperty = homeState.properties[0];
        final location = firstProperty.location;

        if (location != null && location.coordinates.length >= 2) {
          _mapCenter = LatLng(
            location.coordinates[1].toDouble(),
            location.coordinates[0].toDouble(),
          );
        }
      } else if (userLocation.latitude != null &&
          userLocation.longitude != null) {
        _mapCenter = LatLng(userLocation.latitude!, userLocation.longitude!);
      }

      if (userLocation.latitude != null && userLocation.longitude != null) {
        final initialLocation = LatLng(
          userLocation.latitude!,
          userLocation.longitude!,
        );
        exploreController.init(initialLocation, onMarkerTap);
      } else {
        exploreController.searchProperties(onMarkerTap: onMarkerTap);
      }
    });
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final homeState = ref.read(homeControllerProvider);

    if (!_hasAnimatedToData && homeState.properties.isNotEmpty) {
      final firstProperty = homeState.properties[0];
      final location = firstProperty.location;

      if (_mapController != null &&
          location != null &&
          location.coordinates.length >= 2) {
        _hasAnimatedToData = true;

        final newCenter = LatLng(
          location.coordinates[1].toDouble(),
          location.coordinates[0].toDouble(),
        );

        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(newCenter, 16),
        );
      }
    }
  }

  void _onMarkerTap(WidgetRef ref, String propertyId) {
    showExploreDrawer(context, propertyId);
  }

  @override
  Widget build(BuildContext context) {
    final exploreState = ref.watch(exploreControllerProvider);
    final exploreController = ref.read(exploreControllerProvider.notifier);

    final onMarkerTap = (String propertyId) => _onMarkerTap(ref, propertyId);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _mapCenter,
                zoom: 15,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
                if (_mapStyle != null) {
                  _mapController!.setMapStyle(_mapStyle!);
                }

                _mapController!.animateCamera(
                  CameraUpdate.newLatLngZoom(_mapCenter, 16),
                );
              },
              markers: exploreState.propertyMarkers,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              mapType: MapType.normal,
              zoomControlsEnabled: false,
              tiltGesturesEnabled: false,
              rotateGesturesEnabled: false,
              onCameraMove: (pos) =>
                  exploreController.onCameraMove(pos, onMarkerTap),
            ),
          ),

          Positioned(
            bottom: 100,
            right: 20,
            child: FloatingActionButton(
              backgroundColor: const Color.fromARGB(187, 63, 81, 181),
              child: const Icon(Icons.my_location, color: Colors.white),
              onPressed: () async {
                await ref
                    .read(locationProvider.notifier)
                    .fetchAndSaveLocation();
                final newLocation = ref.read(locationProvider);
                if (newLocation.latitude != null &&
                    newLocation.longitude != null) {
                  final pos = LatLng(
                    newLocation.latitude!,
                    newLocation.longitude!,
                  );
                  _mapController!.animateCamera(
                    CameraUpdate.newLatLngZoom(pos, 16),
                  );
                  exploreController.searchProperties(
                    center: pos,
                    onMarkerTap: onMarkerTap,
                  );
                }
              },
            ),
          ),

          ExploreSearchAndFilterBar(
            exploreController: exploreController,
            exploreState: exploreState,
            onMarkerTap: onMarkerTap,
          ),

          if (exploreState.isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.4),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
