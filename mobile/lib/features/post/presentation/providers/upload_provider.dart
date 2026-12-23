import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/features/map/presentation/providers/map_provider.dart';
import 'package:tepilog/features/post/data/photo_cleaner.dart';
import 'package:tepilog/features/post/data/post_repository.dart';
import 'package:tepilog/features/profile/presentation/providers/my_page_provider.dart';
import 'package:tepilog/features/trending/presentation/providers/trending_provider.dart';
import 'package:tepilog/shared/network_message.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';

enum UploadStatus { idle, extractingExif, uploading, error }

class UploadState {
  final UploadStatus status;
  final File? selectedImage;
  final DateTime? exifDate;

  /// Part of the photo that has been sent, 0 to 1.
  final double progress;
  final String? error;

  /// All bytes are out; the server still has to store the photo.
  bool get storing => status == UploadStatus.uploading && progress >= 1;

  UploadState({
    this.status = UploadStatus.idle,
    this.selectedImage,
    this.exifDate,
    this.progress = 0,
    this.error,
  });

  UploadState copyWith({
    UploadStatus? status,
    DateTime? exifDate,
    double? progress,
    String? error,
  }) {
    return UploadState(
      status: status ?? this.status,
      selectedImage: selectedImage,
      exifDate: exifDate ?? this.exifDate,
      progress: progress ?? this.progress,
      error: error,
    );
  }
}

class UploadNotifier extends Notifier<UploadState> {
  @override
  UploadState build() {
    // Signing out invalidates this provider: the photo must not go on under
    // the next user.
    ref.onDispose(() => _cancel?.cancel());
    return UploadState();
  }

  PostRepository get _postRepo => PostRepository(ref.read(dioProvider));

  CancelToken? _cancel;

  /// Of the picked photo, the same for every try, so a retry after a lost
  /// answer does not store it twice.
  String _id = '';

  /// The photo picked last, ready to send: its date, null when it has none, and
  /// the cleaned file, null when it cannot be read. Made at once, because the
  /// picked file is in the cache, which Android empties when storage runs low.
  Future<({DateTime? takenAt, Uint8List? file})> _prepared = Future.value((
    takenAt: null,
    file: null,
  ));

  void setImage(File image) {
    state = UploadState(status: UploadStatus.extractingExif, selectedImage: image);
    _id = _newId();
    _prepared = _prepare(image);
  }

  Future<({DateTime? takenAt, Uint8List? file})> _prepare(File image) async {
    final clean = ref.read(photoCleanerProvider);
    final takenAt = await _extractExif(image);
    try {
      return (takenAt: takenAt, file: await clean(image));
    } catch (e) {
      debugPrint('Photo cannot be cleaned (${e.runtimeType})');
      return (takenAt: takenAt, file: null);
    }
  }

  Future<DateTime?> _extractExif(File image) async {
    // `ref` itself: after an invalidate the getter gives the new one, which is
    // mounted.
    final mine = ref;
    final exifDate = await _postRepo.extractExifDate(image);
    // Another photo was picked while this one was being read, or the user
    // signed out.
    if (!mine.mounted || state.selectedImage != image) return exifDate;
    state = state.copyWith(
      status: state.status == UploadStatus.extractingExif ? UploadStatus.idle : state.status,
      exifDate: exifDate,
    );
    return exifDate;
  }

  /// Sends the picked photo and returns it as stored, or null when that failed
  /// or was called off. The photo stays picked until it is stored.
  Future<PostModel?> upload({
    required double latitude,
    required double longitude,
    String? caption,
    String? locationName,
  }) async {
    final photo = state.selectedImage;
    if (photo == null || state.status == UploadStatus.uploading) return null;

    final cancel = _cancel = CancelToken();
    final (mine, id) = (ref, _id);
    bool gone() => !mine.mounted || cancel.isCancelled;
    state = state.copyWith(status: UploadStatus.uploading, progress: 0);

    try {
      // A fast tap would otherwise send the photo as undated.
      final (:takenAt, :file) = await _prepared;
      if (gone()) return null;
      if (file == null) throw UnreadablePhoto();
      final post = await _postRepo.createPost(
        id: id,
        photo: file,
        latitude: latitude,
        longitude: longitude,
        caption: caption,
        takenAt: takenAt,
        locationName: locationName,
        cancel: cancel,
        onSend: (sent, total) {
          if (!gone() && total > 0) state = state.copyWith(progress: sent / total);
        },
      );
      if (gone()) return null;
      _reloadTabs();
      state = UploadState();
      return post;
    } catch (e) {
      if (gone()) return null;
      debugPrint('Upload failed (${e.runtimeType})');
      state = state.copyWith(status: UploadStatus.error, progress: 0, error: _messageOf(e));
      return null;
    }
  }

  /// All three tabs may be loaded already, without this photo.
  void _reloadTabs() {
    unawaited(ref.read(mapProvider.notifier).loadNearbyLocations());
    ref.invalidate(trendingProvider);
    ref.invalidate(myPageProvider);
  }

  static String _messageOf(Object e) => switch (e) {
    UnreadablePhoto() => 'Foto ini tidak bisa dibaca. Coba pilih foto lain.',
    DioException(response: Response(statusCode: 413)) =>
      'Foto ini terlalu besar. Coba pilih foto lain.',
    DioException(response: Response(statusCode: final int status)) when status >= 500 =>
      'Server sedang bermasalah. Foto dan isiannya masih ada di sini.',
    DioException(response: null) => 'Unggahan terputus. Foto dan isiannya masih ada di sini.',
    _ => networkMessage(e),
  };

  /// Lets go of the photo, and of an upload that is still running.
  void reset() {
    final maybeStored = state.storing;
    _cancel?.cancel();
    _cancel = null;
    state = UploadState();
    if (maybeStored) _reloadTabs();
  }

  /// A random UUID (version 4), the form of the ids in the database.
  static String _newId() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = bytes[6] & 0x0f | 0x40;
    bytes[8] = bytes[8] & 0x3f | 0x80;
    final hex = [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();
    return [
      for (final (from, to) in const [(0, 8), (8, 12), (12, 16), (16, 20), (20, 32)])
        hex.substring(from, to),
    ].join('-');
  }
}

final uploadProvider = NotifierProvider<UploadNotifier, UploadState>(UploadNotifier.new);
