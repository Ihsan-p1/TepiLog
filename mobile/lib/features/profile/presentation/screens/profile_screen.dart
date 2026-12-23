import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/profile/presentation/providers/my_page_provider.dart';
import 'package:tepilog/features/profile/presentation/widgets/my_place_section.dart';
import 'package:tepilog/features/profile/presentation/widgets/saved_link.dart';
import 'package:tepilog/features/profile/presentation/widgets/settings_sheet.dart';
import 'package:tepilog/shared/widgets/tab_page.dart';

const _months = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', //
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// Saya: my photos grouped by place, like the rest of the app.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _expanded = <String>{};

  /// "12 foto di 3 tempat · bergabung Juni 2025"
  String _line(MyPage? page, DateTime? joined) {
    final since = joined == null ? null : '${_months[joined.month - 1]}\u00A0${joined.year}';
    final places = page?.places ?? const <MyPlace>[];
    if (places.isEmpty) return since == null ? '' : 'Bergabung $since';
    final photos = places.fold(0, (n, p) => n + p.photos.length);
    final count = '$photos foto di ${places.length} tempat';
    return since == null ? count : '$count · bergabung $since';
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final page = ref.watch(myPageProvider);
    final scheme = Theme.of(context).colorScheme;

    return TabPage(
      title: user?.username ?? 'Saya',
      line: _line(page.value?.userId == user?.id ? page.value : null, user?.createdAt.toLocal()),
      action: IconButton(
        tooltip: 'Pengaturan',
        style: IconButton.styleFrom(
          backgroundColor: scheme.surfaceContainer,
          foregroundColor: scheme.onSurface,
          fixedSize: const Size.square(48),
        ),
        icon: const Icon(Icons.tune_rounded, size: 22),
        onPressed: () => showSettingsSheet(context),
      ),
      onRefresh: () => ref.refresh(myPageProvider.future),
      slivers: asyncSlivers(
        page,
        keepOld: page.value?.userId == user?.id,
        failure: 'Fotomu gagal dimuat.',
        onRetry: () => ref.invalidate(myPageProvider),
        data: _content,
      ),
    );
  }

  List<Widget> _content(MyPage page) {
    return [
      if (page.saved.isNotEmpty)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          sliver: SliverToBoxAdapter(
            child: SavedLink(saved: page.saved, onOpen: () => context.pushNamed('saved')),
          ),
        ),
      if (page.places.isEmpty)
        const SliverToBoxAdapter(child: _NoPhotos())
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.builder(
            itemCount: page.places.length,
            itemBuilder: (context, i) {
              final place = page.places[i];
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: MyPlaceSection(
                  place: place,
                  expanded: _expanded.contains(place.id),
                  onToggle: () => setState(() =>
                      _expanded.remove(place.id) || _expanded.add(place.id)),
                  onOpenPlace: () =>
                      context.pushNamed('location-detail', pathParameters: {'id': place.id}),
                  onOpenPhoto: (photo) =>
                      context.pushNamed('post-detail', pathParameters: {'id': photo.id}),
                ),
              );
            },
          ),
        ),
    ];
  }
}

class _NoPhotos extends StatelessWidget {
  const _NoPhotos();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 150, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text('Belum ada foto', style: theme.textTheme.headlineSmall),
          ),
          const SizedBox(height: 8),
          Text(
            'Foto yang kamu unggah akan terkumpul di sini, dikelompokkan per tempat.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: () => context.pushNamed('upload'),
            child: const Text('Unggah foto pertama'),
          ),
        ],
      ),
    );
  }
}
