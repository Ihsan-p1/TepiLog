import 'dart:io';
import 'package:dio/dio.dart';
import 'package:exif/exif.dart';
import 'package:flutter/foundation.dart';
import 'package:tepilog/shared/constants/api_constants.dart';

class PostModel {
  final String id;
  final String mediaUrl;
  final String mediaType;
  final String? caption;
  /// When the photo was taken; null when the file carries no capture date.
  final DateTime? takenAt;
  final DateTime uploadedAt;
  final String userId;
  final String locationId;
  final PostUser? user;
  final PostLocation? location;
  final int commentCount;

  PostModel({
    required this.id,
    required this.mediaUrl,
    required this.mediaType,
    this.caption,
    this.takenAt,
    required this.uploadedAt,
    required this.userId,
    required this.locationId,
    this.user,
    this.location,
    this.commentCount = 0,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'],
      mediaUrl: json['media_url'],
      mediaType: json['media_type'],
      caption: json['caption'],
      takenAt: DateTime.tryParse(json['taken_at'] ?? '')?.toLocal(),
      uploadedAt: DateTime.parse(json['uploaded_at']),
      userId: json['user_id'],
      locationId: json['location_id'],
      user: json['user'] != null ? PostUser.fromJson(json['user']) : null,
      location: json['location'] != null ? PostLocation.fromJson(json['location']) : null,
      commentCount: json['_count']?['comments'] ?? 0,
    );
  }

  /// Sorts by capture time, undated photos last in both directions. The id
  /// settles ties the way the API does.
  static int Function(PostModel, PostModel) byCapture({required bool newestFirst}) => (a, b) {
        final (ta, tb) = (a.takenAt, b.takenAt);
        if ((ta == null) != (tb == null)) return ta == null ? 1 : -1;
        final byTime = ta == null ? 0 : ta.compareTo(tb!);
        final order = byTime != 0 ? byTime : a.id.compareTo(b.id);
        return newestFirst ? -order : order;
      };
}

class PostUser {
  final String id;
  final String username;
  final String? avatarUrl;

  PostUser({required this.id, required this.username, this.avatarUrl});

  factory PostUser.fromJson(Map<String, dynamic> json) {
    return PostUser(
      id: json['id'],
      username: json['username'],
      avatarUrl: json['avatar_url'],
    );
  }
}

class PostLocation {
  final String id;
  final String? name;
  final double latitude;
  final double longitude;

  PostLocation({required this.id, this.name, required this.latitude, required this.longitude});

  factory PostLocation.fromJson(Map<String, dynamic> json) {
    return PostLocation(
      id: json['id'],
      name: json['name'],
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}

class PostRepository {
  final Dio _dio;

  PostRepository(this._dio);

  /// Extract EXIF DateTimeOriginal from an image file; null when it has none.
  Future<DateTime?> extractExifDate(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final data = await readExifFromBytes(bytes);

      if (data.containsKey('EXIF DateTimeOriginal')) {
        final dateStr = data['EXIF DateTimeOriginal']!.printable;
        // Format EXIF: "2024:03:15 14:30:00"
        final parts = dateStr.split(' ');
        if (parts.length == 2) {
          final datePart = parts[0].replaceAll(':', '-');
          final date = DateTime.tryParse('$datePart ${parts[1]}');
          // A camera whose clock was never set writes 0000:00:00, which Dart
          // reads as a day in the year -1.
          return date != null && date.year > 0 ? date : null;
        }
      }
    } catch (e) {
      debugPrint('EXIF extraction error: $e');
    }
    return null;
  }

  /// Upload post with photo.
  ///
  /// [id] is made once per picked photo: the server answers a second upload
  /// under the same id with the photo it already has.
  Future<PostModel> createPost({
    required String id,
    required Uint8List photo,
    required double latitude,
    required double longitude,
    String? caption,
    DateTime? takenAt,
    String? locationName,
    CancelToken? cancel,
    ProgressCallback? onSend,
  }) async {
    final formData = FormData.fromMap({
      'id': id,
      'photo': MultipartFile.fromBytes(photo, filename: 'foto.jpg'),
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'caption': ?caption,
      // UTC with a Z: the backend's `new Date()` reads a zoneless string in
      // the server's own time zone.
      'taken_at': ?takenAt?.toUtc().toIso8601String(),
      'location_name': ?locationName,
    });

    final response = await _dio.post(
      ApiConstants.posts,
      data: formData,
      cancelToken: cancel,
      onSendProgress: onSend,
      options: Options(
        contentType: 'multipart/form-data',
        sendTimeout: const Duration(minutes: 2),
        // The server passes the photo on to storage before it answers. Giving up
        // sooner would call a stored photo failed.
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
    return PostModel.fromJson(response.data);
  }

  /// Get posts by location (cursor pagination)
  Future<PostFeedResponse> getPostsByLocation({
    required String locationId,
    String? cursor,
    int limit = 20,
  }) async {
    final response = await _dio.get(
      ApiConstants.posts,
      queryParameters: {
        'location_id': locationId,
        'limit': limit,
        'cursor': ?cursor,
      },
    );

    final List data = response.data['data'];
    return PostFeedResponse(
      posts: data.map((json) => PostModel.fromJson(json)).toList(),
      nextCursor: response.data['nextCursor'],
      hasMore: response.data['hasMore'] ?? false,
    );
  }

  /// Every photo of a place, page by page, newest first.
  /// ponytail: pages of 50, at most 20; a place past 1000 photos gives its newest 1000.
  Future<List<PostModel>> getAllPostsByLocation(String locationId) async {
    final posts = <PostModel>[];
    String? cursor;
    for (var page = 0; page < 20; page++) {
      final feed = await getPostsByLocation(locationId: locationId, cursor: cursor, limit: 50);
      posts.addAll(feed.posts);
      cursor = feed.nextCursor;
      if (!feed.hasMore || cursor == null) break;
    }
    return posts;
  }

  /// Get post detail
  Future<PostModel> getPostDetail(String id) async {
    final response = await _dio.get('${ApiConstants.posts}/$id');
    return PostModel.fromJson(response.data);
  }

  /// The signed-in user's photos, last uploaded first.
  Future<List<PostModel>> getMyPosts() async {
    final response = await _dio.get(ApiConstants.myPosts);
    final List data = response.data;
    return data.map((json) => PostModel.fromJson(json)).toList();
  }

  /// Delete post
  Future<void> deletePost(String id) async {
    await _dio.delete('${ApiConstants.posts}/$id');
  }
}

class PostFeedResponse {
  final List<PostModel> posts;
  final String? nextCursor;
  final bool hasMore;

  PostFeedResponse({
    required this.posts,
    this.nextCursor,
    required this.hasMore,
  });
}
