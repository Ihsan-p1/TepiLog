import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/features/map/presentation/widgets/place_card.dart';
import 'package:tepilog/features/post/data/post_repository.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';

/// The user's own photos of one place, newest capture first.
class MyPlace {
  MyPlace(this.id, this.name, this.photos);

  final String id;
  final String name;
  final List<PostModel> photos;

  /// "8 foto · 2019–2025"
  String get line {
    final years = photos.map((p) => p.takenAt?.year).nonNulls;
    return fotoSpan(photos.length, years.lastOrNull, years.firstOrNull);
  }
}

/// Groups [photos] by place. Places keep the order in which they first
/// appear, so with the API's order the last uploaded place comes first.
List<MyPlace> groupByPlace(List<PostModel> photos) {
  final places = <String, MyPlace>{};
  for (final photo in photos) {
    places
        .putIfAbsent(
          photo.locationId,
          () => MyPlace(photo.locationId, photo.location?.name ?? 'Tempat tanpa nama', []),
        )
        .photos
        .add(photo);
  }
  for (final place in places.values) {
    place.photos.sort(PostModel.byCapture(newestFirst: true));
  }
  return places.values.toList();
}

typedef MyPage = ({String? userId, List<MyPlace> places, List<Location> saved});

/// Everything on Saya, for the signed-in user only. Invalidated after an
/// upload and after saving or unsaving a place.
final myPageProvider = FutureProvider.autoDispose<MyPage>((ref) async {
  final userId = ref.watch(authProvider.select((s) => s.user?.id));
  // Signing out reaches this provider before the screen is gone.
  if (userId == null) {
    return (userId: null, places: const <MyPlace>[], saved: const <Location>[]);
  }
  final dio = ref.watch(dioProvider);
  final photos = PostRepository(dio).getMyPosts();
  final saved = LocationRepository(dio).getSavedLocations();
  // Fails with the request's own error; `(a, b).wait` would wrap it, and the
  // page could not tell a server error from a lost connection.
  await Future.wait([photos, saved]);
  return (userId: userId, places: groupByPlace(await photos), saved: await saved);
}, retry: (_, _) => null); // The screen has its own retry button.
