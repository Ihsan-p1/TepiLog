import 'package:flutter/widgets.dart';
import 'package:tepilog/l10n/app_localizations.dart';
import 'package:tepilog/l10n/app_localizations_id.dart';

export 'package:tepilog/l10n/app_localizations.dart';

/// Fallback used by pure formatting helpers and widget tests that mount a
/// screen without localization delegates.
final AppLocalizations defaultL10n = AppLocalizationsId();

AppLocalizations l10nOf(BuildContext context) =>
    AppLocalizations.of(context) ?? defaultL10n;

extension L10nContext on BuildContext {
  AppLocalizations get l10n => l10nOf(this);
}

const _shortMonthsId = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

const _shortMonthsEn = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const _fullMonthsId = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

const _fullMonthsEn = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

String shortMonth(int month, AppLocalizations l10n) =>
    (l10n.localeName.startsWith('id') ? _shortMonthsId : _shortMonthsEn)[month - 1];

String fullMonth(int month, AppLocalizations l10n) =>
    (l10n.localeName.startsWith('id') ? _fullMonthsId : _fullMonthsEn)[month - 1];

/// Localizes built-in demo place names into the active locale while leaving
/// user-created place names untouched.
String localizePlaceName(String? id, String? name, AppLocalizations l10n) {
  if (name == null) return l10n.unnamedPlace;
  if (!l10n.localeName.startsWith('id') && id == 'seed-loc-prau') {
    return 'Mount Prau';
  }
  return name;
}

/// Translates error messages produced outside a BuildContext (providers,
/// Dio helpers, or Indonesian backend errors) into the active locale.
String localizeError(String message, AppLocalizations l10n) {
  if (message.isEmpty || l10n.localeName.startsWith('id')) return message;
  final d = defaultL10n;
  if (message == d.sessionExpired) return l10n.sessionExpired;
  if (message == d.mapLoadFailed) return l10n.mapLoadFailed;
  if (message == d.uploadUnreadablePhoto) return l10n.uploadUnreadablePhoto;
  if (message == d.uploadTooLargePhoto) return l10n.uploadTooLargePhoto;
  if (message == d.uploadServerProblem) return l10n.uploadServerProblem;
  if (message == d.uploadInterrupted) return l10n.uploadInterrupted;
  if (message == d.serverTroubleRetry) return l10n.serverTroubleRetry;
  if (message == d.serverUnreachableFull) return l10n.serverUnreachableFull;
  if (message == d.appErrorRetry) return l10n.appErrorRetry;

  // Backend responses (Indonesian, with or without a trailing period added by
  // networkMessage).
  final bare = message.endsWith('.') ? message.substring(0, message.length - 1) : message;
  return switch (bare) {
    'Email atau kata sandi salah' => l10n.incorrectCredentials,
    'Email sudah digunakan' => l10n.emailAlreadyRegistered,
    'Nama pengguna sudah digunakan' => l10n.usernameAlreadyTaken,
    'Data sudah digunakan' => l10n.dataAlreadyUsed,
    'Terlalu banyak percobaan, coba lagi dalam beberapa menit' => l10n.tooManyAttempts,
    'Terlalu banyak request, coba lagi nanti' => l10n.tooManyRequests,
    'Ukuran foto maksimal 10 MB' => l10n.photoMaxSize,
    'Kata sandi maksimal 72 karakter' => l10n.passwordTooLong,
    'Kata sandi minimal 8 karakter' ||
    'Kata sandi harus mengandung minimal 1 huruf dan 1 angka' => l10n.passwordRule,
    'Format email tidak valid' => l10n.emailInvalid,
    'Nama pengguna 3 sampai 50 karakter' => l10n.usernameLengthRule,
    'Tidak tersedia di mode demo' => l10n.notAvailableInDemo,
    'Data tidak ditemukan' ||
    'Lokasi tidak ditemukan' ||
    'Post tidak ditemukan' => l10n.notFoundError,
    'Terjadi kesalahan pada server' => l10n.serverTroubleRetry,
    _ => l10n.serverRequestFailed,
  };
}
