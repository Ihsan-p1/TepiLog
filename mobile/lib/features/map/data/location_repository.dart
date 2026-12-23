import 'package:dio/dio.dart';
import 'package:tepilog/shared/constants/api_constants.dart';

class Location {
  final String id;
  final String? name;
  final double latitude;
  final double longitude;
  final int postCount;
  /// Photos uploaded in the last 7 days; only the trending list sends it.
  final int recentPosts;
  final double? distance;
  final String? coverUrl;
  final DateTime? firstTakenAt;
  final DateTime? lastTakenAt;

  Location({
    required this.id,
    this.name,
    required this.latitude,
    required this.longitude,
    required this.postCount,
    this.recentPosts = 0,
    this.distance,
    this.coverUrl,
    this.firstTakenAt,
    this.lastTakenAt,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'],
      name: json['name'],
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      postCount: json['post_count'] ?? 0,
      recentPosts: json['recent_posts'] ?? 0,
      distance: json['distance'] != null ? (json['distance'] as num).toDouble() : null,
      coverUrl: json['cover_url'],
      firstTakenAt: DateTime.tryParse(json['first_taken_at'] ?? ''),
      lastTakenAt: DateTime.tryParse(json['last_taken_at'] ?? ''),
    );
  }
}

class LocationRepository {
  final Dio _dio;

  LocationRepository(this._dio);

  Future<List<Location>> getNearbyLocations({
    required double lat,
    required double lng,
    double radius = 5000,
  }) async {
    final response = await _dio.get(
      ApiConstants.locations,
      queryParameters: {
        'lat': lat,
        'lng': lng,
        'radius': radius,
      },
    );

    final List data = response.data;
    return data.map((json) => Location.fromJson(json)).toList();
  }

  Future<Location> getLocationDetail(String id) async {
    final response = await _dio.get('${ApiConstants.locations}/$id');
    return Location.fromJson(response.data);
  }

  /// Places with photos within 50 km: most new photos first, then most photos.
  Future<List<Location>> getTrendingLocations({
    required double lat,
    required double lng,
  }) async {
    final response = await _dio.get(
      ApiConstants.trending,
      queryParameters: {
        'lat': lat,
        'lng': lng,
      },
    );

    final List data = response.data;
    return data.map((json) => Location.fromJson(json)).toList();
  }

  /// The user's saved places, last saved first.
  Future<List<Location>> getSavedLocations() async {
    final response = await _dio.get(ApiConstants.saved);
    final List data = response.data;
    return data.map((json) => Location.fromJson(json)).toList();
  }

  Future<List<Location>> searchLocations(String query) async {
    final response = await _dio.get(
      ApiConstants.search,
      queryParameters: {'q': query},
    );

    final List data = response.data;
    return data.map((json) => Location.fromJson(json)).toList();
  }
}
