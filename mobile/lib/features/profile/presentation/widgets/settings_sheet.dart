import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/l10n/l10n.dart';

Future<void> showSettingsSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      // Above the floating tab bar.
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => const _SettingsSheet(),
    );

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = ref.watch(authProvider).user;
    final demo = ref.watch(demoModeProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.settingsTooltip, style: theme.textTheme.headlineSmall),
            ),
            _Group(children: [
              _Row(label: l10n.usernameLabel, value: user?.username ?? ''),
              Divider(height: 1, color: theme.colorScheme.outlineVariant),
              _Row(label: l10n.emailLabel, value: user?.email ?? ''),
            ]),
            _Group(children: [
              if (demo) ...[
                _Row(label: l10n.demoPhotosLabel, value: '© Tomorrow'),
                Divider(height: 1, color: theme.colorScheme.outlineVariant),
              ],
              _Row(
                label: l10n.softwareLicences,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'TepiLog',
                  useRootNavigator: true,
                ),
              ),
            ]),
            _Group(children: [
              _Row(
                label: demo ? l10n.leaveDemoMode : l10n.signOut,
                destructive: true,
                onTap: () => _leave(context, ref, demo: demo),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Future<void> _leave(BuildContext context, WidgetRef ref, {required bool demo}) async {
    // Signing out of an account loses nothing; leaving demo deletes its data.
    if (demo && await _confirmLeavingDemo(context) != true) return;
    if (!context.mounted) return;
    final auth = ref.read(authProvider.notifier);
    Navigator.of(context).pop();
    await auth.logout();
  }

  Future<bool?> _confirmLeavingDemo(BuildContext context) {
    final l10n = context.l10n;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.leaveDemoTitle),
        content: Text(l10n.leaveDemoBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.leaveAction),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      );
}

/// A label with its value, which moves below the label in large text; or an
/// action when [onTap] is set.
class _Row extends StatelessWidget {
  const _Row({required this.label, this.value, this.onTap, this.destructive = false});

  final String label;
  final String? value;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      children: [
                        Text(
                          label,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontSize: 15,
                            color: destructive ? scheme.error : null,
                          ),
                        ),
                        if (value != null) Text(value!, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  if (onTap != null && !destructive)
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
