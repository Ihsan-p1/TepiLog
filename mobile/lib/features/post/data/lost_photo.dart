import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// The photo that was picked while Android had closed the app to free memory,
/// or null. It is given out once.
final lostPhotoProvider = Provider<Future<File?> Function()>((ref) => _lostPhoto);

Future<File?> _lostPhoto() async {
  // Only Android closes an app that waits for its camera or gallery.
  if (defaultTargetPlatform != TargetPlatform.android) return null;
  try {
    final photo = (await ImagePicker().retrieveLostData()).file;
    // Its copy is in the cache, which Android may have emptied since.
    return photo != null && await File(photo.path).exists() ? File(photo.path) : null;
  } catch (e) {
    debugPrint('Lost photo not retrieved (${e.runtimeType})');
    return null;
  }
}
