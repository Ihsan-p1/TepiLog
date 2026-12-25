import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/l10n/l10n.dart';

/// A scrolling page under a large left title and one line of context, with
/// pull to refresh. Its end stays clear of the floating tab bar.
class TabPage extends StatelessWidget {
  const TabPage({
    super.key,
    required this.title,
    required this.line,
    required this.onRefresh,
    required this.slivers,
    this.leading,
    this.action,
  });

  final String title;
  final String line;
  final Future<void> Function() onRefresh;
  final List<Widget> slivers;

  /// Sits above the title, for a page that has a way back.
  final Widget? leading;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottom = MediaQuery.of(context).padding.bottom + 24;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.brightness == Brightness.light
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: scheme.onSurface,
            backgroundColor: scheme.surfaceContainer,
            onRefresh: () async {
              try {
                await onRefresh();
              } catch (_) {
                // The page itself says that the reload failed.
              }
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  // The place screen starts at 8 above its back button too.
                  padding: EdgeInsets.fromLTRB(20, leading == null ? 16 : 8, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (leading != null) ...[leading!, const SizedBox(height: 12)],
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: Text(title, style: theme.textTheme.displaySmall),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(line, style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                            ?action,
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                ...slivers,
                SliverToBoxAdapter(child: SizedBox(height: bottom)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The page content for [value]: a spinner while there is nothing to show, a
/// message with a retry when loading failed, else [data].
///
/// Riverpod keeps the last value while it loads again and after a failure.
/// [keepOld] says that this value still belongs on screen: same area, same
/// user. It then stays, under a short notice when the reload failed.
List<Widget> asyncSlivers<T>(
  AsyncValue<T> value, {
  required bool keepOld,
  required String failure,
  required VoidCallback onRetry,
  required List<Widget> Function(T) data,
}) {
  final hasOld = keepOld && value.hasValue;
  if (value.isLoading && !hasOld) {
    return [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Builder(
            builder: (context) => CircularProgressIndicator(
              semanticsLabel: context.l10n.loading,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    ];
  }
  if (value.hasError && !hasOld) {
    return [
      SliverFillRemaining(
        hasScrollBody: false,
        child: _Failure(message: failure, error: value.error, onRetry: onRetry),
      ),
    ];
  }
  return [
    if (value.hasError)
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        sliver: SliverToBoxAdapter(
          child: _StaleNotice(retrying: value.isLoading, onRetry: onRetry),
        ),
      ),
    ...data(value.requireValue),
  ];
}

class _Failure extends StatelessWidget {
  const _Failure({required this.message, required this.error, required this.onRetry});

  final String message;
  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    // A server that answered is not a connection problem.
    final answered = error is DioException && (error as DioException).response != null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Semantics(
            liveRegion: true,
            child: Column(
              children: [
                Text(message, style: text.titleMedium, textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text(
                    answered ? l10n.serverTroubleRetry : l10n.checkConnectionRetry,
                    style: text.bodySmall, textAlign: TextAlign.center),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}

/// Above content that could not be reloaded.
class _StaleNotice extends StatelessWidget {
  const _StaleNotice({required this.retrying, required this.onRetry});

  final bool retrying;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            retrying ? l10n.reloading : l10n.reloadFailed,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: retrying ? null : theme.colorScheme.error),
          ),
        ),
        TextButton(onPressed: retrying ? null : onRetry, child: Text(l10n.retry)),
      ],
    );
  }
}
