import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/features/map/presentation/providers/map_provider.dart';
import 'package:tepilog/features/map/presentation/widgets/place_card.dart';
import 'package:tepilog/features/map/presentation/widgets/place_row.dart';
import 'package:tepilog/features/trending/presentation/providers/trending_provider.dart';
import 'package:tepilog/l10n/l10n.dart';
import 'package:tepilog/shared/widgets/tab_page.dart';

/// "12 foto baru · 2 km". A number never leaves its unit in large text
/// (no-break space).
String recentLine(Location location, [AppLocalizations? l10n]) {
  final t = l10n ?? defaultL10n;
  final photos = t.newPhotoCount(location.recentPosts);
  final meters = location.distance;
  if (meters == null) return photos;
  return meters < 1000
      ? t.lessThanOneKm(photos)
      : t.distanceKm(photos, (meters / 1000).round());
}

/// The places around the map that got the most new photos this week: the
/// busiest as a full photo, the others as a ranked list, then the places with
/// the most photos. So one new photo, or none, never empties the tab.
class TrendingScreen extends ConsumerWidget {
  const TrendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final trending = ref.watch(trendingProvider);
    final area = ref.watch(mapProvider.select((s) => areaOf(s.cameraPosition)));
    // The last answer may be about the area the map has left.
    final here = trending.value?.area == area ? trending.value!.places : null;

    return TabPage(
      title: l10n.trendingTitle,
      line: here == null || here.any((l) => l.recentPosts > 0)
          ? l10n.trendingRecentSubtitle
          : here.isEmpty
              ? l10n.trendingEmptySubtitle
              : l10n.trendingQuietSubtitle,
      onRefresh: () => ref.refresh(trendingProvider.future),
      slivers: asyncSlivers(
        trending,
        keepOld: here != null,
        failure: l10n.listLoadFailed,
        onRetry: () => ref.invalidate(trendingProvider),
        data: (trending) {
          final busy = trending.places.where((l) => l.recentPosts > 0).toList();
          final quiet = trending.places.where((l) => l.recentPosts == 0).toList();
          return [
            if (busy.isNotEmpty) ..._ranked(context, busy),
            if (quiet.isNotEmpty) ..._mostPhotos(context, quiet),
            if (busy.isEmpty) _openMap(context),
          ];
        },
      ),
    );
  }

  void _open(BuildContext context, Location location) =>
      context.pushNamed('location-detail', pathParameters: {'id': location.id});

  List<Widget> _ranked(BuildContext context, List<Location> busy) {
    final l10n = context.l10n;
    final first = busy.first;
    final firstLine = recentLine(first, l10n);
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
        sliver: SliverToBoxAdapter(
          child: PlaceCard(
            location: first,
            // Grows with the text, so three lines of name fit at any size.
            cardHeight: 238 + 3 * (MediaQuery.textScalerOf(context).scale(24) - 24),
            line: firstLine,
            label: l10n.rankPlaceSemantics(
              1,
              localizePlaceName(first.id, first.name, l10n),
              firstLine,
            ),
            onOpen: () => _open(context, first),
          ),
        ),
      ),
      SliverList.builder(
        itemCount: busy.length - 1,
        itemBuilder: (context, i) {
          final place = busy[i + 1];
          return PlaceRow(
            rank: i + 2,
            location: place,
            line: recentLine(place, l10n),
            onOpen: () => _open(context, place),
          );
        },
      ),
    ];
  }

  List<Widget> _mostPhotos(BuildContext context, List<Location> places) {
    final l10n = context.l10n;
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 6),
        sliver: SliverToBoxAdapter(
          child: Semantics(
            header: true,
            child: Text(l10n.mostPhotosNearby,
                style: Theme.of(context).textTheme.titleLarge),
          ),
        ),
      ),
      SliverList.builder(
        itemCount: places.length,
        itemBuilder: (context, i) => PlaceRow(
          location: places[i],
          line: placeLine(places[i], l10n),
          onOpen: () => _open(context, places[i]),
        ),
      ),
    ];
  }

  Widget _openMap(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.panMapToExplore,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.goNamed('home'),
              child: Text(l10n.openMap),
            ),
          ],
        ),
      ),
    );
  }
}
