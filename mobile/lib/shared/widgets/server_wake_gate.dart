import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/shared/providers/server_status_provider.dart';
import 'package:tepilog/shared/widgets/photo_backdrop.dart';

/// Shows the app while the backend answers, and a wait screen while a
/// sleeping backend wakes up. Demo mode skips the server entirely.
class ServerWakeGate extends ConsumerWidget {
  const ServerWakeGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void enterDemo() => ref.read(authProvider.notifier).enterDemo();

    final screen = switch (ref.watch(serverStatusProvider)) {
      ServerStatus.checking || ServerStatus.ready => null,
      ServerStatus.waking => PhotoBackdrop(
          asset: PhotoBackdrop.dawn,
          children: [
            const _Title('Menyambungkan ke server'),
            _Waiting(since: ref.read(serverStatusProvider.notifier).waitedBefore),
            const SizedBox(height: 22),
            FilledButton(
              style: PhotoBackdrop.mainButton,
              onPressed: enterDemo,
              child: const Text('Coba tanpa akun dulu'),
            ),
          ],
        ),
      ServerStatus.failed => PhotoBackdrop(
          asset: PhotoBackdrop.dawn,
          children: [
            const _Title('Server tidak bisa dihubungi'),
            const Text('Periksa koneksi, lalu coba lagi.'),
            const SizedBox(height: 22),
            FilledButton(
              style: PhotoBackdrop.mainButton,
              onPressed: ref.read(serverStatusProvider.notifier).check,
              child: const Text('Coba lagi'),
            ),
            const SizedBox(height: 10),
            // Without a server the first screen is unreachable, so the way in
            // without an account has to be here too.
            OutlinedButton(
              style: PhotoBackdrop.secondButton,
              onPressed: enterDemo,
              child: const Text('Coba tanpa akun'),
            ),
          ],
        ),
    };

    // A sign-in form may be half filled in when the wait screen comes up, so it
    // stays under it. Screens with a session start again: they asked a server
    // that did not answer.
    final signedIn = ref.watch(
      authProvider.select((s) => s.status == AuthStatus.authenticated),
    );
    final covered = screen != null;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!covered || !signedIn)
          ExcludeFocus(
            excluding: covered,
            child: Offstage(offstage: covered, child: child),
          ),
        ?screen,
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Semantics(
          header: true,
          // It takes the place of whatever was on screen.
          liveRegion: true,
          child: Text(text,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
        ),
      );
}

class _Waiting extends StatefulWidget {
  const _Waiting({required this.since});

  final Duration since;

  @override
  State<_Waiting> createState() => _WaitingState();
}

class _WaitingState extends State<_Waiting> {
  late final Timer _timer;
  late int _seconds = widget.since.inSeconds;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
        const Duration(seconds: 1), (_) => setState(() => _seconds++));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _seconds <= 60
                ? 'Biasanya sekitar 1 menit. Sudah $_seconds detik.'
                : 'Lebih lama dari biasanya. Sudah $_seconds detik.',
          ),
          const SizedBox(height: 18),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              // Time passed until the app gives up; the server usually answers
              // before that.
              value: (_seconds / kWakeTimeout.inSeconds).clamp(0, 1),
              color: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      );
}
