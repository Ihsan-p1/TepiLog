import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/features/map/presentation/providers/map_provider.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';

typedef MapArea = (int, int);
typedef Trending = ({MapArea area, List<Location> places});

/// The square of about a kilometre that holds [center].
MapArea areaOf(LatLng center) =>
    ((center.latitude * 100).round(), (center.longitude * 100).round());

/// Places around the centre of the map. Asks again once the map has moved to
/// another square; Riverpod waits with that until the tab is on screen.
final trendingProvider = FutureProvider.autoDispose<Trending>((ref) async {
  final area = ref.watch(mapProvider.select((s) => areaOf(s.cameraPosition)));
  final center = ref.read(mapProvider).cameraPosition;
  final places = await LocationRepository(ref.watch(dioProvider))
      .getTrendingLocations(lat: center.latitude, lng: center.longitude);
  return (area: area, places: places);
}, retry: (_, _) => null); // The screen has its own retry button.
