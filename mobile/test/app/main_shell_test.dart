import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tepilog/app/main_shell.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/features/post/data/lost_photo.dart';
import 'package:tepilog/features/post/data/photo_cleaner.dart';
import 'package:tepilog/features/post/presentation/providers/upload_provider.dart';

class _Demo extends DemoModeNotifier {
  _Demo(this.on);
  final bool on;

  @override
  bool build() => on;
}

void main() {
  late List<int> taps;

  Future<void> pumpShell(WidgetTester tester, int index, {bool demo = false, File? lost, Future<File?> Function()? ask}) {
    taps = [];
    return tester.pumpWidget(ProviderScope(
      overrides: [
        demoModeProvider.overrideWith(() => _Demo(demo)),
        lostPhotoProvider.overrideWithValue(ask ?? () async => lost),
        photoCleanerProvider.overrideWithValue((_) async => Uint8List(1)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: MainShell(
          currentIndex: index,
          onTabChanged: taps.add,
          child: const SizedBox.expand(),
        ),
      ),
    ));
  }

  testWidgets('only the open tab shows its label', (tester) async {
    await pumpShell(tester, 1);

    expect(find.text('Ramai'), findsOneWidget);
    for (final other in ['Peta', 'Unggah', 'Saya']) {
      expect(find.text(other), findsNothing);
    }
  });

  testWidgets('every tab is named for screen readers and reports its index',
      (tester) async {
    await pumpShell(tester, 0);

    for (final label in ['Peta', 'Ramai', 'Unggah', 'Saya']) {
      await tester.tap(find.bySemanticsLabel(label));
    }
    expect(taps, [0, 1, 2, 3]);
  });

  testWidgets('a photo picked while the app was closed opens Unggah', (tester) async {
    final photo = File('assets/demo/prau/prau-01.jpg');
    await pumpShell(tester, 0, lost: photo);
    await tester.pump();
    expect(taps, [2]);
    final c = ProviderScope.containerOf(tester.element(find.byType(MainShell)));
    expect(c.read(uploadProvider).selectedImage!.path, photo.path);
  });

  testWidgets('a photo picked after the app came back behind the gallery opens Unggah', (
    tester,
  ) async {
    File? lost;
    await pumpShell(tester, 0, ask: () async => lost);
    await tester.pump();
    expect(taps, isEmpty);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 500));
    // The plugin copies the photo after the app is in front again.
    lost = File('assets/demo/prau/prau-01.jpg');
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(taps, [2]);
  });

  testWidgets('tabs are at least 48 dp', (tester) async {
    await pumpShell(tester, 0);

    final size = tester.getSize(find.bySemanticsLabel('Saya'));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('demo mode keeps the photo credit on screen', (tester) async {
    await pumpShell(tester, 0, demo: true);

    expect(find.textContaining('foto © Tomorrow'), findsOneWidget);
  });
}
