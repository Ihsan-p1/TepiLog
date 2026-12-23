import 'package:flutter/material.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/features/map/presentation/widgets/place_thumb.dart';

/// A place in a list: its cover ringed in the photo's colour, name and [line].
class PlaceRow extends StatelessWidget {
  const PlaceRow({
    super.key,
    required this.location,
    required this.line,
    required this.onOpen,
    this.rank,
    this.action = 'Buka',
  });

  final Location location;
  final String line;
  final VoidCallback onOpen;
  final int? rank;

  /// What a tap does, for screen readers.
  final String action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = location.name ?? 'Tempat tanpa nama';

    return Semantics(
      button: true,
      label: rank == null ? '$action $name, $line' : 'Peringkat $rank, $name, $line',
      excludeSemantics: true,
      onTap: onOpen,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
          child: Row(
            children: [
              if (rank != null) ...[
                // Room for two digits, so the covers line up at any text size.
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(22),
                  child: Text(
                    '$rank',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              PlaceThumb(cover: location.coverUrl),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.titleMedium),
                    Text(line, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
