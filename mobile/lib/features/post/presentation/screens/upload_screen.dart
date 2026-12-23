import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/demo/presentation/demo_mode_provider.dart';
import 'package:tepilog/features/map/presentation/providers/map_provider.dart';
import 'package:tepilog/features/post/presentation/providers/upload_provider.dart';
import 'package:tepilog/features/post/presentation/screens/place_picker_screen.dart';
import 'package:tepilog/features/post/presentation/widgets/upload_fields.dart';

/// A new photo on one page: the photo with its date, its place, and a caption
/// if there is one.
class UploadScreen extends ConsumerStatefulWidget {
  const UploadScreen({super.key});

  @override
  ConsumerState<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends ConsumerState<UploadScreen> {
  final _caption = TextEditingController();
  final _picker = ImagePicker();
  PickedPlace? _place;
  bool _picking = false;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    // The plugin answers a second tap with an error of its own.
    if (_picking) return;
    _picking = true;
    try {
      final image = await _picker.pickImage(source: source, maxWidth: 1920);
      if (image != null && mounted) {
        ref.read(uploadProvider.notifier).setImage(File(image.path));
      }
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'Kamera tidak bisa dibuka. Periksa izin kamera di pengaturan HP.'
                : 'Galeri tidak bisa dibuka. Periksa izin foto di pengaturan HP.',
          ),
        ),
      );
    } finally {
      _picking = false;
    }
  }

  Future<void> _replacePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => const PhotoSourceSheet(),
    );
    if (source != null) await _pickPhoto(source);
  }

  Future<void> _pickPlace(File photo) async {
    final place = await Navigator.of(context).push<PickedPlace>(
      MaterialPageRoute(
        builder: (_) => PlacePickerScreen(
          // Where the photo was going, or where the user last looked.
          start: _place?.point ?? ref.read(mapProvider).cameraPosition,
          photoUrl: 'file:${photo.path}',
        ),
      ),
    );
    if (place != null && mounted) setState(() => _place = place);
  }

  Future<void> _upload(PickedPlace place) async {
    FocusScope.of(context).unfocus();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.maybeOf(context);
    final page = ModalRoute.of(context);
    final caption = _caption.text.trim();
    final accessible = MediaQuery.accessibleNavigationOf(context);

    final post = await ref
        .read(uploadProvider.notifier)
        .upload(
          latitude: place.point.latitude,
          longitude: place.point.longitude,
          caption: caption.isEmpty ? null : caption,
          locationName: place.name,
        );
    if (post == null || !mounted) return;

    // A dialog of this page may be open; it goes too.
    navigator
      ..popUntil((route) => route == page)
      ..pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Foto masuk ke ${post.location?.name ?? place.name}'),
        duration: const Duration(seconds: 6),
        // A message with an action stays until it is closed, unless told so.
        persist: accessible,
        action: router == null
            ? null
            : SnackBarAction(
                label: 'Lihat',
                onPressed: () =>
                    router.pushNamed('location-detail', pathParameters: {'id': post.locationId}),
              ),
      ),
    );
  }

  /// Leaving throws the photo and what was filled in away, so ask first.
  Future<void> _leave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (_) =>
          _LeaveQuestion(nothingFilledIn: _place == null && _caption.text.trim().isEmpty),
    );
    if (leave != true || !mounted) return;
    ref.read(uploadProvider.notifier).reset();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final upload = ref.watch(uploadProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final photo = upload.selectedImage;
    final place = _place;
    final busy = upload.status == UploadStatus.uploading;

    return PopScope(
      canPop: photo == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _leave();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: theme.brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: IconButton(
                            tooltip: 'Tutup',
                            style: IconButton.styleFrom(
                              backgroundColor: scheme.surfaceContainer,
                              foregroundColor: scheme.onSurface,
                              fixedSize: const Size.square(48),
                            ),
                            icon: const Icon(Icons.close_rounded, size: 22),
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Semantics(
                          header: true,
                          child: Text('Foto baru', style: theme.textTheme.displaySmall),
                        ),
                        if (photo == null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Tanggal ambilnya dibaca dari foto',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 22),
                          PhotoSourceTiles(onPick: _pickPhoto),
                        ] else ...[
                          const SizedBox(height: 16),
                          PickedPhoto(photo: photo, onReplace: busy ? null : _replacePhoto),
                          const SizedBox(height: 10),
                          CaptureDate(upload: upload),
                          const SizedBox(height: 16),
                          PlaceField(place: place, onTap: busy ? null : () => _pickPlace(photo)),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _caption,
                            enabled: !busy,
                            minLines: 2,
                            maxLines: 6,
                            maxLength: 1000,
                            buildCounter:
                                (_, {required currentLength, required isFocused, maxLength}) =>
                                    currentLength < 900 ? null : Text('$currentLength/$maxLength'),
                            scrollPadding: const EdgeInsets.all(48),
                            textCapitalization: TextCapitalization.sentences,
                            decoration: AppTheme.labelled(
                              'Keterangan (opsional)',
                            ).copyWith(alignLabelWithHint: true),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            ref.watch(demoModeProvider)
                                ? 'Tanpa akun, foto ini hanya tersimpan di HP ini.'
                                : 'Semua pengguna TepiLog bisa melihat foto ini.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (photo != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: UploadBar(
                      upload: upload,
                      onUpload: place == null ? null : () => _upload(place),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks before the photo is let go. Follows the upload, which goes on under it.
class _LeaveQuestion extends ConsumerWidget {
  const _LeaveQuestion({required this.nothingFilledIn});

  final bool nothingFilledIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upload = ref.watch(uploadProvider);
    final (title, line, stay, leave) = switch (upload) {
      UploadState(storing: true) => (
        'Tutup halaman ini?',
        'Fotonya sudah terkirim dan mungkin tetap tersimpan.',
        'Tunggu',
        'Tutup',
      ),
      UploadState(status: UploadStatus.uploading) => (
        'Batalkan unggahan?',
        'Tempat dan keterangannya ikut hilang.',
        'Lanjut mengunggah',
        'Batalkan',
      ),
      _ => (
        'Buang foto ini?',
        nothingFilledIn
            ? 'Kamu perlu memilih fotonya lagi.'
            : 'Tempat dan keterangannya ikut hilang.',
        'Lanjut mengisi',
        'Buang',
      ),
    };
    return AlertDialog(
      title: Text(title),
      content: Text(line),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(stay)),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(leave),
        ),
      ],
    );
  }
}
