import 'package:flutter/material.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/features/map/presentation/providers/map_provider.dart';
import 'package:tepilog/l10n/l10n.dart';
import 'package:tepilog/shared/widgets/tepi_image.dart';

/// "20 foto · 2019–2025": photo count and the years the photos span.
String placeLine(Location location, [AppLocalizations? l10n]) => fotoSpan(
      location.postCount,
      location.firstTakenAt?.toLocal().year,
      location.lastTakenAt?.toLocal().year,
      l10n,
    );

String fotoSpan(int count, int? firstYear, int? lastYear, [AppLocalizations? l10n]) {
  final photos = (l10n ?? defaultL10n).photoCount(count);
  if (firstYear == null || lastYear == null) return photos;
  return firstYear == lastYear ? '$photos · $lastYear' : '$photos · $firstYear–$lastYear';
}

/// The line under the map title. Reloads on every camera move keep the old
/// count on screen instead of flashing the loading text.
String mapCountLine(MapState state, [AppLocalizations? l10n]) {
  final t = l10n ?? defaultL10n;
  if (state.error != null) return localizeError(state.error!, t);
  if (state.locations.isEmpty) {
    return state.isLoading ? t.loadingPlaces : t.noPhotosInArea;
  }
  return t.placesInArea(state.locations.length);
}

/// The selected place as its newest photo, floating above the tab bar.
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.location,
    required this.onOpen,
    this.cardHeight = height,
    this.line,
    this.label,
  });

  static const height = 168.0;

  final Location location;
  final VoidCallback onOpen;
  final double cardHeight;

  /// Replaces the photo count and years under the name.
  final String? line;

  /// Replaces what a screen reader says for the card.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final name = localizePlaceName(location.id, location.name, l10n);
    final line = this.line ?? placeLine(location, l10n);
    final radius = BorderRadius.circular(24);

    return Semantics(
      button: true,
      label: label ?? l10n.openPlaceSemantics(l10n.openAction, name, line),
      excludeSemantics: true,
      onTap: onOpen,
      child: Container(
        height: cardHeight,
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 28, offset: Offset(0, 12)),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: Colors.black,
            child: InkWell(
              onTap: onOpen,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (location.coverUrl != null) TepiImage(location.coverUrl!),
                  // The shade grows with the text, so white type reads on a
                  // bright photo at every text size.
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Flexible(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 72),
                          child: const _Shade(from: 0, to: 0.5, child: SizedBox.expand()),
                        ),
                      ),
                      _Shade(
                        from: 0.5,
                        to: 0.7,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                // The small card has room for one line only.
                                maxLines: cardHeight > height ? 3 : 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.headlineSmall?.copyWith(color: Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Text(line, style: text.bodySmall?.copyWith(color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A black fade between two opacities, from top to bottom.
class _Shade extends StatelessWidget {
  const _Shade({required this.from, required this.to, required this.child});

  final double from;
  final double to;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: from),
              Colors.black.withValues(alpha: to),
            ],
          ),
        ),
        child: child,
      );
}
