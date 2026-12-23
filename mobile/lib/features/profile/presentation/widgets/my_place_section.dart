import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/features/map/presentation/widgets/year_chapters.dart';
import 'package:tepilog/features/post/data/post_repository.dart';
import 'package:tepilog/features/profile/presentation/providers/my_page_provider.dart';
import 'package:tepilog/shared/providers/photo_scheme_provider.dart';
import 'package:tepilog/shared/widgets/tepi_image.dart';

const _gap = 4.0;

/// One place on Saya: its name and up to three of my photos as one block.
/// "+5" opens the rest right here, as only my photos of the place.
class MyPlaceSection extends ConsumerWidget {
  const MyPlaceSection({
    super.key,
    required this.place,
    required this.expanded,
    required this.onToggle,
    required this.onOpenPlace,
    required this.onOpenPhoto,
  });

  final MyPlace place;

  /// Has no effect on a place whose photos all fit the block.
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onOpenPlace;
  final ValueChanged<PostModel> onOpenPhoto;

  bool get _open => expanded && place.photos.length > 3;

  /// Closing a long grid must not leave the reader at some later place: go to
  /// the top of this section first when it has scrolled away.
  void _collapse(BuildContext context) {
    final box = context.findRenderObject()!;
    final position = Scrollable.of(context).position;
    final top = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
    if (position.pixels > top) {
      position.jumpTo(top.clamp(position.minScrollExtent, position.maxScrollExtent));
    }
    onToggle();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent =
        ref
            .watch(photoSchemeProvider((place.photos.first.mediaUrl, theme.brightness)))
            .value
            ?.primary ??
        scheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          header: true,
          label: 'Buka ${place.name}, ${place.line}',
          excludeSemantics: true,
          onTap: onOpenPlace,
          child: InkWell(
            onTap: onOpenPlace,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Expanded(
                    // Room below a heading that wraps in large text.
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(place.name, style: theme.textTheme.titleLarge),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 8),
                              Flexible(child: Text(place.line, style: theme.textTheme.bodySmall)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  // The glyph has 7 dp of air; this puts its tip on the photo edge.
                  Transform.translate(
                    offset: const Offset(7, 0),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_open)
          _grid()
        else
          ClipRRect(borderRadius: BorderRadius.circular(16), child: _block(context)),
        if (_open)
          Semantics(
            button: true,
            expanded: true,
            label: 'Tampilkan lebih sedikit foto ${place.name}',
            excludeSemantics: true,
            onTap: () => _collapse(context),
            child: TextButton(
              onPressed: () => _collapse(context),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(64, 48),
              ),
              child: const Text('Tampilkan lebih sedikit'),
            ),
          ),
      ],
    );
  }

  Widget _tile(int i, {double radius = 0, double aspectRatio = 1, int? thumb = kThumb}) => PhotoTile(
    post: place.photos[i],
    thumb: thumb,
    name: 'Foto ${i + 1} dari ${place.photos.length}, ${place.name},',
    radius: radius,
    aspectRatio: aspectRatio,
    onTap: () => onOpenPhoto(place.photos[i]),
  );

  /// All photos, like a place with one year.
  /// ponytail: builds every tile at once; switch to a sliver grid if someone
  /// has hundreds of photos of one place.
  Widget _grid() => GridView.count(
    crossAxisCount: 3,
    mainAxisSpacing: _gap,
    crossAxisSpacing: _gap,
    shrinkWrap: true,
    padding: EdgeInsets.zero,
    physics: const NeverScrollableScrollPhysics(),
    children: [for (var i = 0; i < place.photos.length; i++) _tile(i, radius: 8)],
  );

  Widget _block(BuildContext context) {
    final photos = place.photos;
    if (photos.length == 1) return _tile(0, aspectRatio: 3 / 2, thumb: null);
    if (photos.length == 2) {
      return Row(
        children: [
          Expanded(child: _tile(0)),
          const SizedBox(width: _gap),
          Expanded(child: _tile(1)),
        ],
      );
    }
    final hidden = photos.length - 3;
    return AspectRatio(
      aspectRatio: 1.62,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 2, child: _tile(0, thumb: kLargeThumb)),
          const SizedBox(width: _gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _tile(1)),
                const SizedBox(height: _gap),
                Expanded(child: hidden == 0 ? _tile(2) : _more(context, hidden)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _more(BuildContext context, int hidden) {
    return Semantics(
      button: true,
      expanded: false,
      label: 'Lihat $hidden foto lainnya di ${place.name}',
      excludeSemantics: true,
      onTap: onToggle,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Only a picture here: a keyboard must not stop at the covered photo.
          ExcludeFocus(child: _tile(2)),
          Material(
            color: Colors.black.withValues(alpha: 0.5),
            child: InkWell(
              onTap: onToggle,
              focusColor: Colors.white.withValues(alpha: 0.4),
              child: Center(
                child: Text(
                  '+$hidden',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
