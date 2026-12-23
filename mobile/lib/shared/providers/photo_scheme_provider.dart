import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:tepilog/shared/widgets/tepi_image.dart';

/// "Warna dari Foto": the colours a photo lends to the UI around it.
///
/// The tonalSpot variant keeps the photo's hue at a fixed chroma and tone (40
/// light, 80 dark), so a dark or hazy photo still gives an accent that reads.
/// The fidelity variant does not: it follows the photo's tone, and a dusk photo
/// came out near-black.
/// ponytail: a photo with no usable colour (pure grey fog) falls back to the
/// library's default blue; a neutral fallback needs our own scoring.
Future<ColorScheme?> schemeFromPhoto(ImageProvider photo, Brightness brightness) async =>
    _schemeOf(await seedFromPhoto(photo), brightness);

ColorScheme? _schemeOf(Color? seed, Brightness brightness) => seed == null
    ? null // Callers keep the theme's neutral colours.
    : ColorScheme.fromSeed(seedColor: seed, brightness: brightness);

/// The photo's most usable colour, or null when the photo cannot be loaded.
///
/// The same steps as `ColorScheme.fromImageProvider`, except that the search
/// runs in another isolate. There it takes about 140 ms a photo on a fast
/// laptop, which on the main isolate froze a list of covers.
Future<Color?> seedFromPhoto(ImageProvider photo) async {
  try {
    final pixels = await _samplePixels(photo);
    return Color(await Isolate.run(() => _dominantArgb(pixels)));
  } catch (_) {
    return null;
  }
}

Future<int> _dominantArgb(Uint32List pixels) async {
  final found = await QuantizerCelebi().quantize(pixels, 128);
  final counts = {
    for (final MapEntry(key: abgr, value: count) in found.colorToCount.entries)
      (abgr & 0xFF00FF00) | ((abgr & 0xFF) << 16) | ((abgr >> 16) & 0xFF): count,
  };
  return Score.score(counts, desired: 1).first;
}

/// [photo] drawn at most 112 px large, as raw pixels.
Future<Uint32List> _samplePixels(ImageProvider photo) async {
  final loaded = Completer<ImageInfo>();
  final stream = photo.resolve(ImageConfiguration.empty);
  final listener = ImageStreamListener(
    (info, _) => loaded.isCompleted ? info.dispose() : loaded.complete(info),
    onError: (Object error, _) {
      if (!loaded.isCompleted) loaded.completeError(error);
    },
  );
  stream.addListener(listener);
  try {
    final info = await loaded.future.timeout(const Duration(seconds: 10));
    final image = info.image;
    final scale = 112 / (image.width > image.height ? image.width : image.height);
    final size = Size(image.width * scale, image.height * scale);
    final recorder = ui.PictureRecorder();
    paintImage(
      canvas: Canvas(recorder),
      rect: Offset.zero & size,
      image: image,
      filterQuality: FilterQuality.none,
    );
    final sample =
        await recorder.endRecording().toImage(size.width.ceil(), size.height.ceil());
    final bytes = await sample.toByteData();
    sample.dispose();
    info.dispose();
    return bytes!.buffer.asUint32List();
  } finally {
    stream.removeListener(listener);
  }
}

/// One search per photo, shared by both themes. A photo that could not be
/// loaded is tried again the next time it is on screen.
final _photoSeedProvider = FutureProvider.autoDispose.family<Color?, String>((ref, url) async {
  final seed = await seedFromPhoto(tepiThumb(url));
  if (seed != null) ref.keepAlive();
  return seed;
});

/// The scheme for a photo URL and theme brightness.
final photoSchemeProvider =
    FutureProvider.autoDispose.family<ColorScheme?, (String, Brightness)>((ref, key) async {
  final seed = await ref.watch(_photoSeedProvider(key.$1).future);
  if (seed != null) ref.keepAlive();
  return _schemeOf(seed, key.$2);
});
