import 'package:flutter/material.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/l10n/l10n.dart';
import 'package:tepilog/shared/widgets/tepi_image.dart';

/// "2 tempat disimpan" with the covers of the last ones saved.
class SavedLink extends StatelessWidget {
  const SavedLink({super.key, required this.saved, required this.onOpen});

  final List<Location> saved;
  final VoidCallback onOpen;

  static const _size = 40.0;
  static const _step = 28.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final covers = saved.map((l) => l.coverUrl).nonNulls.take(3).toList();
    final label = l10n.savedPlacesLink(saved.length);

    return Semantics(
      button: true,
      label: '${l10n.openAction} $label',
      excludeSemantics: true,
      onTap: onOpen,
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
              child: Row(
                children: [
                  if (covers.isEmpty)
                    const SizedBox(width: 8)
                  else
                    SizedBox(
                      width: _size + _step * (covers.length - 1),
                      height: _size,
                      child: Stack(
                        children: [
                          for (final (i, url) in covers.indexed)
                            Positioned(
                              left: _step * i,
                              child: Container(
                                width: _size,
                                height: _size,
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainer,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.all(2),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: TepiImage(url, thumb: kThumb),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(fontSize: 15),
                    ),
                  ),
                  // The glyph has 7 dp of air on this side.
                  Transform.translate(
                    offset: const Offset(7, 0),
                    child: Icon(Icons.chevron_right_rounded,
                        size: 22, color: scheme.onSurfaceVariant),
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
