import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/features/map/presentation/widgets/place_thumb.dart';
import 'package:tepilog/l10n/l10n.dart';
import 'package:tepilog/shared/providers/photo_scheme_provider.dart';

/// How far one arrow key or screen reader action moves the point.
const kPinStepMeters = 25;

/// The photo on a stem; the dot at its end is the point.
class PlacePin extends ConsumerStatefulWidget {
  const PlacePin({super.key, required this.photoUrl, required this.focus, required this.onStep});

  final String photoUrl;
  final FocusNode focus;
  final ValueChanged<TraversalDirection> onStep;

  @override
  ConsumerState<PlacePin> createState() => _PlacePinState();
}

class _PlacePinState extends ConsumerState<PlacePin> {
  static const _dot = 9.0;

  Map<TraversalDirection, String> _ways(AppLocalizations l10n) => {
    TraversalDirection.up: l10n.nudgeNorth,
    TraversalDirection.down: l10n.nudgeSouth,
    TraversalDirection.right: l10n.nudgeEast,
    TraversalDirection.left: l10n.nudgeWest,
  };

  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent =
        ref.watch(photoSchemeProvider((widget.photoUrl, theme.brightness))).value?.primary ??
        scheme.onSurface;
    return Semantics(
      container: true,
      label: l10n.photoPinSemantics,
      customSemanticsActions: {
        for (final MapEntry(key: to, value: name) in _ways(l10n).entries)
          CustomSemanticsAction(label: l10n.nudgePinAction(kPinStepMeters, name)): () =>
              widget.onStep(to),
      },
      child: FocusableActionDetector(
        focusNode: widget.focus,
        onShowFocusHighlight: (on) => setState(() => _focused = on),
        actions: {
          DirectionalFocusIntent: CallbackAction<DirectionalFocusIntent>(
            onInvoke: (intent) => widget.onStep(intent.direction),
          ),
        },
        // Fingers go through to the map.
        child: IgnorePointer(
          // Lifts the pin so that the centre of the dot is the point.
          child: Transform.translate(
            offset: const Offset(0, _dot / 2),
            child: FractionalTranslation(
              key: const ValueKey('pin'),
              translation: const Offset(0, -0.5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        const BoxShadow(
                          color: Color(0x47000000),
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        ),
                        if (_focused) BoxShadow(color: scheme.onSurface, spreadRadius: 3),
                      ],
                    ),
                    child: PlaceThumb(cover: widget.photoUrl),
                  ),
                  Container(width: 3, height: 16, color: accent),
                  Container(
                    key: const ValueKey('dot'),
                    width: _dot,
                    height: _dot,
                    decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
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
