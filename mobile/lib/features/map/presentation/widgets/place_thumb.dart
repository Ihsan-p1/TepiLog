import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/shared/providers/photo_scheme_provider.dart';
import 'package:tepilog/shared/widgets/tepi_image.dart';

/// A place's cover in a ring of the photo's own colour.
class PlaceThumb extends ConsumerWidget {
  const PlaceThumb({super.key, required this.cover, this.size = 66});

  final String? cover;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final url = cover;
    final accent = url == null
        ? null
        : ref.watch(photoSchemeProvider((url, theme.brightness))).value?.primary;

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        border: Border.all(color: accent ?? scheme.outline, width: 2),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.21),
        child: url == null
            ? ColoredBox(
                color: scheme.surfaceContainerHigh,
                child: Icon(Icons.photo_outlined, color: scheme.onSurfaceVariant),
              )
            : TepiImage(url, thumb: kThumb),
      ),
    );
  }
}
