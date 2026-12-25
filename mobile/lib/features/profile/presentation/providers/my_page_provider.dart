import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/features/map/presentation/widgets/place_card.dart';
import 'package:tepilog/features/post/data/post_repository.dart';
import 'package:tepilog/l10n/l10n.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';

/// The user's own photos of one place, newest capture first.
class MyPlace {
  MyPlace(this.id, this.name, this.photos, {this.isUnnamed = false});

  final String id;
  final String name;
  final List<PostModel> photos;
  final bool isUnnamed;

  String nameFor(AppLocalizations l10n) =>
      isUnnamed ? l10n.unnamedPlace : localizePlaceName(id, name, l10n);

  /// "8 foto · 2019–2025" / "8 photos · 2019–2025"
  String get line => lineFor(defaultL10n);

  String lineFor(AppLocalizations l10n) {
    final years = photos.map((p) => p.takenAt?.year).nonNulls;
    return fotoSpan(photos.length, years.lastOrNull, years.firstOrNull, l10n);
  }
}

/// Groups [photos] by place. Places keep the order in which they first
/// appear, so with the API's order the last uploaded place comes first.
List<MyPlace> groupByPlace(List<PostModel> photos) {
  final places = <String, MyPlace>{};
  for (final photo in photos) {
    final rawName = photo.location?.name;
    places
        .putIfAbsent(
          photo.locationId,
          () => MyPlace(
            photo.locationId,
            rawName ?? defaultL10n.unnamedPlace,
            [],
            isUnnamed: rawName == null,
          ),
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
