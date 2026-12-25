import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/map/presentation/widgets/place_card.dart';
import 'package:tepilog/features/map/presentation/widgets/place_row.dart';
import 'package:tepilog/features/profile/presentation/providers/my_page_provider.dart';
import 'package:tepilog/l10n/l10n.dart';
import 'package:tepilog/shared/widgets/tab_page.dart';

/// The places behind "2 tempat disimpan" on Saya, last saved first.
class SavedPlacesScreen extends ConsumerWidget {
  const SavedPlacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final page = ref.watch(myPageProvider);
    final userId = ref.watch(authProvider.select((s) => s.user?.id));
    final scheme = Theme.of(context).colorScheme;
    final count = page.value?.saved.length;

    return TabPage(
      title: l10n.savedTitle,
      line: switch (count) {
        null => '',
        0 => l10n.noSavedPlaces,
        _ => l10n.placeCount(count),
      },
      leading: IconButton(
        tooltip: l10n.back,
        style: IconButton.styleFrom(
          backgroundColor: scheme.surfaceContainer,
          foregroundColor: scheme.onSurface,
          fixedSize: const Size.square(48),
        ),
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      onRefresh: () => ref.refresh(myPageProvider.future),
      slivers: asyncSlivers(
        page,
        keepOld: page.value?.userId == userId,
        failure: l10n.listLoadFailed,
        onRetry: () => ref.invalidate(myPageProvider),
        data: (page) => [
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
          if (page.saved.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverToBoxAdapter(
                child: Text(
                  l10n.emptySavedBody,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          SliverList.builder(
            itemCount: page.saved.length,
            itemBuilder: (context, i) {
              final place = page.saved[i];
              return PlaceRow(
                location: place,
                line: placeLine(place, l10n),
                onOpen: () =>
                    context.pushNamed('location-detail', pathParameters: {'id': place.id}),
              );
            },
          ),
        ],
      ),
    );
  }
}
