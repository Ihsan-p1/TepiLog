import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/auth/presentation/widgets/auth_form.dart';
import 'package:tepilog/l10n/l10n.dart';
import 'package:tepilog/shared/widgets/photo_backdrop.dart';

/// The first screen without a session: what the app is, a way in without an
/// account, and the two forms one tap away.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    // Sent here by an ended session: say why.
    if (ref.read(authProvider).error != kSessionExpired) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.sessionExpired)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return PhotoBackdrop(
      asset: PhotoBackdrop.dusk,
      children: [
        Semantics(
          header: true,
          child: Text(
            'TepiLog',
            style: text.displaySmall?.copyWith(
              color: Colors.white,
              fontSize: 46,
              letterSpacing: -1.6,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.welcomeTagline,
          style: text.bodyLarge?.copyWith(color: Colors.white, height: 1.4),
        ),
        const SizedBox(height: 26),
        FilledButton(
          style: PhotoBackdrop.mainButton,
          onPressed: () => ref.read(authProvider.notifier).enterDemo(),
          child: Text(l10n.tryWithoutAccount),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          style: PhotoBackdrop.secondButton,
          onPressed: () => context.pushNamed('login'),
          child: Text(l10n.signIn),
        ),
        const SizedBox(height: 6),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            minimumSize: const Size(64, 48),
          ),
          onPressed: () => context.pushNamed('register'),
          child: otherFormLabel(
            context,
            l10n.noAccountPrompt,
            l10n.signUp,
            quiet: Colors.white70,
          ),
        ),
      ],
    );
  }
}
