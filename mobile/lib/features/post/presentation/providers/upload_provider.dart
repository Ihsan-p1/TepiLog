import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/features/map/presentation/providers/map_provider.dart';
import 'package:tepilog/features/post/data/post_repository.dart';
import 'package:tepilog/features/profile/presentation/providers/my_page_provider.dart';
import 'package:tepilog/features/trending/presentation/providers/trending_provider.dart';
import 'package:tepilog/shared/providers/dio_provider.dart';

enum UploadStatus { idle, pickingImage, extractingExif, uploading, success, error }

class UploadState {
  final UploadStatus status;
  final File? selectedImage;
  final DateTime? exifDate;
  final PostModel? createdPost;
  final String? error;

  UploadState({
    this.status = UploadStatus.idle,
    this.selectedImage,
    this.exifDate,
    this.createdPost,
    this.error,
  });

  UploadState copyWith({
    UploadStatus? status,
    File? selectedImage,
    DateTime? exifDate,
    PostModel? createdPost,
    String? error,
  }) {
    return UploadState(
      status: status ?? this.status,
      selectedImage: selectedImage ?? this.selectedImage,
      exifDate: exifDate ?? this.exifDate,
      createdPost: createdPost ?? this.createdPost,
      error: error,
    );
  }
}

class UploadNotifier extends Notifier<UploadState> {
  @override
  UploadState build() => UploadState();

  PostRepository get _postRepo => PostRepository(ref.read(dioProvider));

  /// The date of the photo picked last; null when it has none.
  Future<DateTime?> _exifRead = Future.value();

  void setImage(File image) {
    state = UploadState(
      status: UploadStatus.extractingExif,
      selectedImage: image,
    );
    _exifRead = _extractExif(image);
  }

  Future<DateTime?> _extractExif(File image) async {
    final exifDate = await _postRepo.extractExifDate(image);
    // Another photo was picked while this one was being read, or the user
    // signed out.
    if (!ref.mounted || state.selectedImage != image) return exifDate;
    state = state.copyWith(
      status: state.status == UploadStatus.extractingExif ? UploadStatus.idle : state.status,
      exifDate: exifDate,
    );
    return exifDate;
  }

  Future<void> upload({
    required double latitude,
    required double longitude,
    String? caption,
    String? locationName,
  }) async {
    final photo = state.selectedImage;
    if (photo == null) return;

    state = state.copyWith(status: UploadStatus.uploading, error: null);

    try {
      // A fast tap would otherwise send the photo as undated.
      final takenAt = await _exifRead;
      // Signed out meanwhile: this photo must not go out under the next user.
      if (!ref.mounted) return;
      final post = await _postRepo.createPost(
        photo: photo,
        latitude: latitude,
        longitude: longitude,
        caption: caption,
        takenAt: takenAt,
        locationName: locationName,
      );
      if (!ref.mounted) return;

      state = state.copyWith(
        status: UploadStatus.success,
        createdPost: post,
      );
      // All three tabs may be loaded already, without this photo.
      unawaited(ref.read(mapProvider.notifier).loadNearbyLocations());
      ref.invalidate(trendingProvider);
      ref.invalidate(myPageProvider);
    } catch (e) {
      debugPrint('Upload error detailed: $e');
      if (!ref.mounted) return;
      state = state.copyWith(
        status: UploadStatus.error,
        error: 'Gagal mengupload foto. Silakan coba lagi.',
      );
    }
  }

  void reset() {
    state = UploadState();
  }
}

final uploadProvider = NotifierProvider<UploadNotifier, UploadState>(UploadNotifier.new);
