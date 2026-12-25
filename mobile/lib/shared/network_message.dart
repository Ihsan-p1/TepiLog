import 'package:dio/dio.dart';
import 'package:tepilog/l10n/l10n.dart';

/// What to tell the user about a failed request: the server's own words, or
/// what went wrong on the way there.
String networkMessage(Object? error, [AppLocalizations? l10n]) {
  final t = l10n ?? defaultL10n;
  return switch (error) {
    DioException(response: Response(data: {'error': final String message})) =>
      localizeError('$message.', t),
    DioException(response: Response()) => t.serverTroubleRetry,
    DioException() => t.serverUnreachableFull,
    _ => t.appErrorRetry,
  };
}
