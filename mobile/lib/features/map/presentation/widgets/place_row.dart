import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/shared/providers/photo_scheme_provider.dart';
import 'package:tepilog/shared/widgets/tepi_image.dart';

/// A place in a list: its cover ringed in the photo's colour, name and [line].
class PlaceRow extends ConsumerWidget {
  const PlaceRow({
    super.key,
    required this.location,
    required this.line,
    required this.onOpen,
    this.rank,
  });

  final Location location;
  final String line;
  final VoidCallback onOpen;
  final int? rank;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = location.name ?? 'Tempat tanpa nama';
    final cover = location.coverUrl;
    final accent = cover == null
        ? null
        : ref.watch(photoSchemeProvider((cover, theme.brightness))).value?.primary;

    return Semantics(
      button: true,
      label: rank == null ? 'Buka $name, $line' : 'Peringkat $rank, $name, $line',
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
              Container(
                width: 66,
                height: 66,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  border: Border.all(color: accent ?? scheme.outline, width: 2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: cover == null
                      ? ColoredBox(
                          color: scheme.surfaceContainerHigh,
                          child: Icon(Icons.photo_outlined, color: scheme.onSurfaceVariant),
                        )
                      : TepiImage(cover, thumb: kThumb),
                ),
              ),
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
