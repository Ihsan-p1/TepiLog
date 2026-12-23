import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/map/presentation/widgets/place_thumb.dart';
import 'package:tepilog/features/post/presentation/providers/upload_provider.dart';
import 'package:tepilog/features/post/presentation/screens/place_picker_screen.dart';
import 'package:tepilog/features/post/presentation/widgets/photo_pager.dart';
import 'package:tepilog/shared/providers/photo_scheme_provider.dart';

const _sources = [
  (ImageSource.gallery, Icons.photo_library_outlined, 'Galeri', 'Pilih foto yang sudah ada'),
  (ImageSource.camera, Icons.photo_camera_outlined, 'Kamera', 'Ambil foto sekarang'),
];

/// The two ways to a photo, as the whole page.
class PhotoSourceTiles extends StatelessWidget {
  const PhotoSourceTiles({super.key, required this.onPick});

  final ValueChanged<ImageSource> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final (source, icon, label, line) in _sources)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: MergeSemantics(
              child: Semantics(
                button: true,
                child: Material(
                  color: theme.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onPick(source),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 148),
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(icon, size: 28),
                          const SizedBox(height: 36),
                          Text(label, style: theme.textTheme.headlineSmall),
                          const SizedBox(height: 3),
                          Text(line, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The same two ways when a photo is replaced. Pops the chosen source.
class PhotoSourceSheet extends StatelessWidget {
  const PhotoSourceSheet({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Semantics(
            header: true,
            child: Text('Ganti foto', style: Theme.of(context).textTheme.headlineSmall),
          ),
        ),
        for (final (source, icon, label, line) in _sources)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: Icon(icon),
            title: Text(label, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text(line),
            onTap: () => Navigator.of(context).pop(source),
          ),
        const SizedBox(height: 8),
      ],
    ),
  );
}

class PickedPhoto extends StatelessWidget {
  const PickedPhoto({super.key, required this.photo, required this.onReplace});

  final File photo;
  final VoidCallback? onReplace;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 3 / 2,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              photo,
              fit: BoxFit.cover,
              cacheWidth: 1080,
              semanticLabel: 'Foto yang akan diunggah',
              errorBuilder: (_, _, _) => ColoredBox(
                color: scheme.surfaceContainerHigh,
                child: Icon(Icons.photo_outlined, color: scheme.onSurfaceVariant),
              ),
            ),
            Positioned(
              right: 10,
              bottom: 6,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xB3111214),
                  disabledBackgroundColor: const Color(0x66111214),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white60,
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.padded,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                onPressed: onReplace,
                child: const Text('Ganti foto'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// When the photo was taken, or what it means that the file does not say.
class CaptureDate extends StatelessWidget {
  const CaptureDate({super.key, required this.upload});

  final UploadState upload;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final reading = upload.exifDate == null && upload.status == UploadStatus.extractingExif;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          reading ? 'Membaca tanggal foto…' : captureLine(upload.exifDate),
          style: text.titleMedium,
        ),
        if (!reading && upload.exifDate == null)
          Text(
            'Foto ini tidak menyimpan tanggal ambil, jadi masuk ke bab “Tanpa tanggal”.',
            style: text.bodySmall,
          ),
      ],
    );
  }
}

/// The chosen place, or the question for one.
class PlaceField extends StatelessWidget {
  const PlaceField({super.key, required this.place, required this.onTap});

  final PickedPlace? place;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final place = this.place;
    final existing = place?.existing;
    final (title, line) = switch (place) {
      null => ('Pilih tempat', 'Di mana foto ini diambil?'),
      PickedPlace(existing: null) => (place.name, 'Tempat baru'),
      _ when existing!.postCount == 0 => (place.name, 'Foto pertama di tempat ini'),
      _ => (place.name, 'Bergabung dengan ${existing.postCount} foto lain'),
    };

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: place == null ? '$title. $line' : 'Tempat: $title. $line. Ketuk untuk mengganti',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
              child: Row(
                children: [
                  if (existing != null)
                    PlaceThumb(cover: existing.coverUrl, size: 54)
                  else
                    SizedBox.square(
                      dimension: 54,
                      child: Icon(
                        place == null
                            ? Icons.add_location_alt_outlined
                            : Icons.location_on_outlined,
                      ),
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleMedium),
                        Text(line, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  // The glyph has 7 dp of air on this side.
                  Transform.translate(
                    offset: const Offset(7, 0),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: scheme.onSurfaceVariant,
                    ),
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

/// The button at the foot of the page, with progress or what went wrong.
class UploadBar extends ConsumerWidget {
  const UploadBar({super.key, required this.upload, required this.onUpload});

  final UploadState upload;

  /// Null until a place is chosen.
  final VoidCallback? onUpload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final photo = upload.selectedImage;
    final accent = photo == null
        ? null
        : ref.watch(photoSchemeProvider(('file:${photo.path}', theme.brightness))).value?.primary;
    final busy = upload.status == UploadStatus.uploading;
    final failed = upload.status == UploadStatus.error;
    final sent = upload.progress;
    final storing = upload.storing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (busy)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            // Two messages, not a hundred percentages.
            child: Semantics(
              container: true,
              liveRegion: true,
              excludeSemantics: true,
              label: storing ? 'Menyimpan foto' : 'Mengunggah foto',
              child: LinearProgressIndicator(
                value: storing ? null : sent,
                color: accent ?? scheme.onSurface,
                backgroundColor: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        if (failed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Semantics(
              liveRegion: true,
              child: Text(
                upload.error ?? '',
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
              ),
            ),
          ),
        FilledButton(
          style: busy ? AppTheme.busyButton(scheme) : null,
          onPressed: busy ? null : onUpload,
          child: Text(
            busy
                ? (storing ? 'Menyimpan foto…' : 'Mengunggah ${(sent * 100).floor()}%')
                : failed
                ? 'Coba lagi'
                : 'Unggah',
          ),
        ),
      ],
    );
  }
}
