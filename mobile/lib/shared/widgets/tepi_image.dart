import 'dart:io';

import 'package:flutter/material.dart';

/// Where a post photo lives: bundled demo asset (`asset:`), a file saved by
/// demo mode (`file:`), or a Cloudinary URL.
ImageProvider tepiImageProvider(String url) {
  if (url.startsWith('asset:')) return AssetImage(url.substring('asset:'.length));
  if (url.startsWith('file:')) return FileImage(File(url.substring('file:'.length)));
  return NetworkImage(url);
}

/// Edge of the small square photos in lists, grids, pins and for the accent
/// colour. All of them use this one size, so a photo is downloaded once.
const kThumb = 360;

/// Edge of the leading photo of a block on Saya.
const kLargeThumb = 720;

const _cloudinaryUpload = '/image/upload/';

/// The photo cut to a square of [size] pixels: about 10 KB instead of the 50 to
/// 90 KB of the stored photo, which is up to 1080 px wide. Photos that are
/// already on the phone are only decoded smaller, uncut.
ImageProvider tepiThumb(String url, [int size = kThumb]) {
  if (url.startsWith('https://res.cloudinary.com/') && url.contains(_cloudinaryUpload)) {
    return NetworkImage(url.replaceFirst(
        _cloudinaryUpload, '${_cloudinaryUpload}c_fill,w_$size,h_$size,q_auto,f_auto/'));
  }
  return ResizeImage(tepiImageProvider(url), height: size);
}

/// Shows a post photo from any of the sources [tepiImageProvider] knows, or a
/// square [thumb] of it.
class TepiImage extends StatelessWidget {
  const TepiImage(this.url, {super.key, this.fit = BoxFit.cover, this.thumb});

  final String url;
  final BoxFit fit;
  final int? thumb;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Image(
      image: thumb == null ? tepiImageProvider(url) : tepiThumb(url, thumb!),
      fit: fit,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : ColoredBox(color: scheme.surfaceContainerHigh, child: const SizedBox.expand()),
      errorBuilder: (context, _, _) => ColoredBox(
        color: scheme.surfaceContainerHigh,
        child: Center(child: Icon(Icons.photo_outlined, color: scheme.onSurfaceVariant)),
      ),
    );
  }
}
