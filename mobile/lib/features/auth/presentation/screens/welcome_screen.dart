import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/auth/presentation/widgets/auth_form.dart';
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(kSessionExpired)));
    });
  }

  @override
  Widget build(BuildContext context) {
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
          'Setiap tempat menyimpan fotonya sendiri, dari tahun ke tahun.',
          style: text.bodyLarge?.copyWith(color: Colors.white, height: 1.4),
        ),
        const SizedBox(height: 26),
        FilledButton(
          style: PhotoBackdrop.mainButton,
          onPressed: () => ref.read(authProvider.notifier).enterDemo(),
          child: const Text('Coba tanpa akun'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          style: PhotoBackdrop.secondButton,
          onPressed: () => context.pushNamed('login'),
          child: const Text('Masuk'),
        ),
        const SizedBox(height: 6),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            minimumSize: const Size(64, 48),
          ),
          onPressed: () => context.pushNamed('register'),
          child: otherFormLabel(context, 'Belum punya akun?', 'Daftar', quiet: Colors.white70),
        ),
      ],
    );
  }
}
