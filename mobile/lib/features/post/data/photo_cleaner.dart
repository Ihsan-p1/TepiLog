import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The photo cannot be decoded, so it cannot be cleaned and must not be sent.
class UnreadablePhoto implements Exception {}

/// Draws the photo anew as a JPEG: upright, and without the data the camera
/// put in the file. That holds the coordinates and the serial number of the
/// camera, and everyone can download the photo.
final photoCleanerProvider = Provider<Future<Uint8List> Function(File)>((ref) => cleanPhoto);

Future<Uint8List> cleanPhoto(File photo) async {
  try {
    final clean = await FlutterImageCompress.compressWithFile(
      photo.path,
      // Only makes a photo smaller, never larger.
      minWidth: 1920,
      minHeight: 1920,
      quality: 90,
    );
    if (clean != null && clean.isNotEmpty) return clean;
  } catch (_) {
    // Falls through: never the original instead.
  }
  throw UnreadablePhoto();
}
