import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tepilog/features/demo/data/demo_geo.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';

const kMinMapRadiusMeters = 5000.0;
const kDefaultMapRadiusMeters = 15000.0;
const kMaxMapRadiusMeters = 50000.0;

/// Radius in metres needed to cover [bounds] from [center], clamped to the
/// server's 50 km ceiling and at least 5 km for zoomed-in views.
double visibleRadiusMeters(LatLng center, LatLngBounds bounds) {
  final ne = distanceMeters(
    center.latitude,
    center.longitude,
    bounds.northeast.latitude,
    bounds.northeast.longitude,
  );
  final sw = distanceMeters(
    center.latitude,
    center.longitude,
    bounds.southwest.latitude,
    bounds.southwest.longitude,
  );
  final furthest = ne > sw ? ne : sw;
  if (furthest <= 0 || furthest.isNaN) return kDefaultMapRadiusMeters;
  return furthest.clamp(kMinMapRadiusMeters, kMaxMapRadiusMeters).toDouble();
}

class MapState {
  final LatLng cameraPosition;
  final double searchRadius;
  final List<Location> locations;
  final bool isLoading;
  final String? error;

  MapState({
    required this.cameraPosition,
    this.searchRadius = kDefaultMapRadiusMeters,
    this.locations = const [],
    this.isLoading = false,
    this.error,
  });

  MapState copyWith({
    LatLng? cameraPosition,
    double? searchRadius,
    List<Location>? locations,
    bool? isLoading,
    String? error,
  }) {
    return MapState(
      cameraPosition: cameraPosition ?? this.cameraPosition,
      searchRadius: searchRadius ?? this.searchRadius,
      locations: locations ?? this.locations,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class MapNotifier extends Notifier<MapState> {
  @override
  MapState build() {
    return MapState(
      cameraPosition: ref.watch(demoModeProvider)
          ? kDemoCenter
          : const LatLng(-6.2088, 106.8456), // Jakarta default
    );
  }

  LocationRepository get _locationRepo => LocationRepository(ref.read(dioProvider));

  Future<void> loadNearbyLocations({double? radius}) async {
    // Kept: after an invalidate `ref` gives the new one, which is mounted.
    final mine = ref;
    final effectiveRadius = radius == null
        ? state.searchRadius
        : radius.clamp(kMinMapRadiusMeters, kMaxMapRadiusMeters).toDouble();
    state = state.copyWith(searchRadius: effectiveRadius, isLoading: true, error: null);
    try {
      final locations = await _locationRepo.getNearbyLocations(
        lat: state.cameraPosition.latitude,
        lng: state.cameraPosition.longitude,
        radius: effectiveRadius,
      );
      if (!mine.mounted) return; // Signed out meanwhile.

      state = state.copyWith(locations: locations, isLoading: false);
    } catch (e) {
      if (!mine.mounted) return;
      state = state.copyWith(isLoading: false, error: 'Gagal memuat peta');
    }
  }

  void updateCameraPosition(LatLng position) {
    state = state.copyWith(cameraPosition: position);
  }
}

final mapProvider = NotifierProvider<MapNotifier, MapState>(MapNotifier.new);
