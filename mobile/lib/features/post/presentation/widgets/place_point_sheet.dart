import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/map/data/location_repository.dart';
import 'package:tepilog/features/map/presentation/widgets/place_card.dart';
import 'package:tepilog/features/map/presentation/widgets/place_thumb.dart';
import 'package:tepilog/l10n/l10n.dart';
import 'package:tepilog/shared/network_message.dart';

/// What the point under the pin means for the photo: it joins a place that is
/// already there, or starts a new one that needs a name.
class PlacePointSheet extends StatelessWidget {
  const PlacePointSheet({
    super.key,
    required this.found,
    required this.checking,
    required this.moving,
    required this.name,
    required this.onRetry,
    required this.onUse,
  });

  /// The last answer: the place at the point, or null for no place there.
  final AsyncValue<Location?>? found;

  /// A newer point is being checked. The last answer stays in view meanwhile,
  /// so the sheet does not jump and the name field does not lose the keyboard.
  final bool checking;

  /// The map is under a finger, so the pin is not at the checked point.
  final bool moving;
  final TextEditingController name;
  final VoidCallback onRetry;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final failed = !checking && (found?.hasError ?? false);
    final place = found?.value;
    final isNew = (found?.hasValue ?? false) && place == null;
    final (title, line) = switch (place) {
      _ when checking => (l10n.checkingSpotTitle, l10n.checkingSpotBody),
      _ when failed => (l10n.cannotCheckSpotTitle, networkMessage(found?.error, l10n)),
      null => (l10n.newPlaceLabel, l10n.newPlacePrompt),
      Location(:final id, :final name, :final distance) => () {
        final displayName = localizePlaceName(id, name, l10n);
        return (
          displayName,
          // Closer than a finger can aim.
          (distance ?? 0) < 10
              ? l10n.photoJoinsThisPlace
              : l10n.spotNearExistingPlace(
                  distance!.round(),
                  name == null ? l10n.thisPlacePronoun : displayName,
                ),
        );
      }(),
    };
    final detail = place != null
        ? Opacity(
            opacity: checking ? 0.4 : 1,
            child: _Summary(place: place),
          )
        : isNew
        ? TextField(
            controller: name,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.words,
            // The server takes no more.
            maxLength: 255,
            decoration: AppTheme.labelled(l10n.placeNameLabel).copyWith(counterText: ''),
          )
        : null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: const [
          BoxShadow(color: Color(0x24000000), blurRadius: 30, offset: Offset(0, -10)),
        ],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The map cannot be read out; what it found can.
              Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(title, style: theme.textTheme.headlineSmall),
                    ),
                    const SizedBox(height: 4),
                    Text(line, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              if (detail != null) ...[const SizedBox(height: 16), detail],
              const SizedBox(height: 16),
              ListenableBuilder(
                listenable: name,
                builder: (context, _) => FilledButton(
                  onPressed: failed
                      ? onRetry
                      : checking || moving || (isNew && name.text.trim().isEmpty)
                      ? null
                      : onUse,
                  child: Text(failed ? l10n.retry : l10n.useThisPlace),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.moveSpotHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.place});

  final Location place;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Row(
      children: [
        PlaceThumb(cover: place.coverUrl, size: 54),
        const SizedBox(width: 12),
        Expanded(child: Text(photosLine(place, l10n), style: theme.textTheme.titleMedium)),
      ],
    );
  }
}

/// "20 foto · 2019–2025", or that there are none yet.
String photosLine(Location place, [AppLocalizations? l10n]) {
  final t = l10n ?? defaultL10n;
  return place.postCount == 0 ? t.noPhotosYet : placeLine(place, t);
}
