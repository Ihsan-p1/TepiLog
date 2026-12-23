import 'package:dio/dio.dart';

/// What to tell the user about a failed request: the server's own words, or
/// what went wrong on the way there.
String networkMessage(Object? error) => switch (error) {
  DioException(response: Response(data: {'error': final String message})) => '$message.',
  DioException(response: Response()) => 'Server sedang bermasalah. Coba lagi sebentar lagi.',
  DioException() => 'Server tidak bisa dihubungi. Periksa koneksi, lalu coba lagi.',
  _ => 'Ada yang salah di aplikasi. Coba lagi.',
};
