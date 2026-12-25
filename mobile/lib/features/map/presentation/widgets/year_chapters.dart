import 'package:flutter/material.dart';
import 'package:tepilog/features/post/data/post_repository.dart';
import 'package:tepilog/l10n/l10n.dart';
import 'package:tepilog/shared/widgets/tepi_image.dart';

/// One year of a place's photos, newest photo first. [year] is null for the
/// photos without a capture date.
class YearChapter {
  YearChapter(this.year, this.posts);

  final int? year;
  final List<PostModel> posts;

  String get title => titleFor(defaultL10n);

  String titleFor(AppLocalizations l10n) => year?.toString() ?? l10n.undatedTitle;

  /// "Mei–Agu · 8 foto": the months the year's photos span and their count.
  String get line => lineFor(defaultL10n);

  String lineFor(AppLocalizations l10n) {
    final months = posts.map((p) => p.takenAt?.month).nonNulls.toSet().toList()..sort();
    final photos = l10n.photoCount(posts.length);
    if (months.isEmpty) return photos;
    final span = months.length == 1
        ? shortMonth(months.first, l10n)
        : '${shortMonth(months.first, l10n)}–${shortMonth(months.last, l10n)}';
    return '$span · $photos';
  }
}

/// Groups photos into chapters by capture year (local time), newest first,
/// with undated photos in a chapter of their own at the end.
List<YearChapter> chaptersByYear(List<PostModel> posts) {
  final sorted = [...posts]..sort(PostModel.byCapture(newestFirst: true));
  final chapters = <YearChapter>[];
  for (final post in sorted) {
    if (chapters.isEmpty || chapters.last.year != post.takenAt?.year) {
      chapters.add(YearChapter(post.takenAt?.year, []));
    }
    chapters.last.posts.add(post);
  }
  return chapters;
}

/// "2025 ● Mei · 8 foto". [asChapter] names it a chapter heading for
/// screen readers; a single-year place has no chapters to move between.
class ChapterTitle extends StatelessWidget {
  const ChapterTitle({
    super.key,
    required this.chapter,
    required this.accent,
    this.asChapter = true,
  });

  final YearChapter chapter;
  final Color accent;
  final bool asChapter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final label = Text(
      chapter.titleFor(l10n),
      style: text.headlineSmall?.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final title = asChapter
        ? Semantics(
            header: true,
            label: chapter.year == null
                ? l10n.chapterUndatedSemantics
                : l10n.chapterYearSemantics(chapter.year!),
            child: ExcludeSemantics(child: label),
          )
        : label;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Words, unlike a year, can outgrow the row in large text. The wider
        // share keeps "tanggal" in one piece at 2.0x.
        chapter.year == null ? Flexible(flex: 3, child: title) : title,
        const SizedBox(width: 10),
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Flexible(child: Text(chapter.lineFor(l10n), style: text.bodySmall)),
      ],
    );
  }
}

/// A year as a chapter: its newest photo as the cover, the year under it,
/// then the rest of the year in a row that runs off the right edge.
const _stripGap = 4.0;

class YearChapterView extends StatelessWidget {
  const YearChapterView({
    super.key,
    required this.chapter,
    required this.accent,
    required this.onOpen,
  });

  final YearChapter chapter;
  final Color accent;
  final ValueChanged<PostModel> onOpen;

  @override
  Widget build(BuildContext context) {
    final cover = chapter.posts.first;
    final rest = chapter.posts.skip(1).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: PhotoTile(
            post: cover,
            radius: 16,
            aspectRatio: 3 / 2,
            thumb: null,
            onTap: () => onOpen(cover),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ChapterTitle(chapter: chapter, accent: accent),
        ),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: 8),
          // Four tiles line up with the cover's edges; a fifth peeks into
          // the right gutter so the row reads as swipeable.
          LayoutBuilder(builder: (context, box) {
            final tile = (box.maxWidth - 40 - 3 * _stripGap) / 4;
            return SizedBox(
              height: tile,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: rest.length,
                separatorBuilder: (_, _) => const SizedBox(width: _stripGap),
                itemBuilder: (context, i) => SizedBox(
                  width: tile,
                  child: PhotoTile(post: rest[i], radius: 8, onTap: () => onOpen(rest[i])),
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}

/// A photo that opens on tap; named by its capture date for screen readers.
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    super.key,
    required this.post,
    required this.radius,
    required this.onTap,
    this.aspectRatio = 1,
    this.name,
    this.thumb = kThumb,
  });

  final PostModel post;
  final double radius;
  final VoidCallback onTap;
  final double aspectRatio;

  /// What a screen reader says before the date.
  final String? name;

  /// Edge of the square photo to load, or null for the whole photo.
  final int? thumb;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = post.takenAt;
    final prefix = name ?? l10n.photoLabel;
    final shape = BorderRadius.circular(radius);
    return Semantics(
      button: true,
      label: t == null
          ? l10n.photoUndatedSemantics(prefix)
          : l10n.photoDatedSemantics(prefix, '${t.day} ${shortMonth(t.month, l10n)} ${t.year}'),
      excludeSemantics: true,
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ClipRRect(
          borderRadius: shape,
          child: Material(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            child: Ink.image(
              image: thumb == null
                  ? tepiImageProvider(post.mediaUrl)
                  : tepiThumb(post.mediaUrl, thumb!),
              fit: BoxFit.cover,
              child: InkWell(onTap: onTap),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sticky row of years; the chip of the chapter in view is filled with that
/// chapter's photo colour.
class YearBar extends StatelessWidget {
  const YearBar({
    super.key,
    required this.chapters,
    required this.active,
    required this.accents,
    required this.onSelect,
  });

  /// 56 dp, taller when large system text grows the chips.
  static double heightOf(BuildContext context) {
    final pill = MediaQuery.textScalerOf(context).scale(20) + 12;
    return (pill > 48 ? pill : 48) + 8;
  }

  final List<YearChapter> chapters;
  final int active;
  final List<Color> accents;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ColoredBox(
      color: scheme.surface,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 4),
        itemCount: chapters.length,
        separatorBuilder: (_, _) => const SizedBox.shrink(),
        itemBuilder: (context, i) {
          final selected = i == active;
          final fill = selected ? accents[i] : scheme.surfaceContainerHigh;
          final ink = ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
              ? Colors.white
              : const Color(0xFF111214);
          final chipTitle = chapters[i].titleFor(l10n);
          return Semantics(
            button: true,
            selected: selected,
            label: chapters[i].year == null
                ? chipTitle
                : l10n.yearSemantics(chapters[i].year!),
            excludeSemantics: true,
            onTap: () => onSelect(i),
            child: InkWell(
              onTap: () => onSelect(i),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                constraints: const BoxConstraints(minWidth: 64, minHeight: 48),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: AnimatedContainer(
                  duration: MediaQuery.of(context).disableAnimations
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    chipTitle,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
