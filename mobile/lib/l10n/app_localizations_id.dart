// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get navMap => 'Peta';

  @override
  String get navTrending => 'Ramai';

  @override
  String get navUpload => 'Unggah';

  @override
  String get navProfile => 'Saya';

  @override
  String get demoBanner => 'Mode demo · data lokal · foto © Tomorrow';

  @override
  String get back => 'Kembali';

  @override
  String get close => 'Tutup';

  @override
  String get retry => 'Coba lagi';

  @override
  String get cancel => 'Batal';

  @override
  String get loading => 'Memuat';

  @override
  String get processing => 'Memproses';

  @override
  String get unnamedPlace => 'Tempat tanpa nama';

  @override
  String get openAction => 'Buka';

  @override
  String get chooseAction => 'Pilih';

  @override
  String get userFallback => 'pengguna';

  @override
  String get photoLabel => 'Foto';

  @override
  String get checkConnectionRetry => 'Periksa koneksi, lalu coba lagi.';

  @override
  String get serverTroubleRetry =>
      'Server sedang bermasalah. Coba lagi sebentar lagi.';

  @override
  String get serverUnreachable => 'Server tidak bisa dihubungi';

  @override
  String get serverUnreachableFull =>
      'Server tidak bisa dihubungi. Periksa koneksi, lalu coba lagi.';

  @override
  String get appErrorRetry => 'Ada yang salah di aplikasi. Coba lagi.';

  @override
  String get reloading => 'Memuat ulang…';

  @override
  String get reloadFailed => 'Gagal memuat ulang.';

  @override
  String get connectingToServer => 'Menyambungkan ke server';

  @override
  String get tryWithoutAccountFirst => 'Coba tanpa akun dulu';

  @override
  String get tryWithoutAccount => 'Coba tanpa akun';

  @override
  String wakeUsuallyOneMin(int seconds) {
    return 'Biasanya sekitar 1 menit. Sudah $seconds detik.';
  }

  @override
  String wakeLongerThanUsual(int seconds) {
    return 'Lebih lama dari biasanya. Sudah $seconds detik.';
  }

  @override
  String get welcomeTagline =>
      'Setiap tempat punya ceritanya sendiri dari waktu ke waktu.';

  @override
  String get signIn => 'Masuk';

  @override
  String get signInSubtitle => 'Lanjutkan arsip fotomu';

  @override
  String get signUp => 'Daftar';

  @override
  String get createAccount => 'Buat akun';

  @override
  String get createAccountSubtitle => 'Untuk mengunggah dan menyimpan tempat';

  @override
  String get noAccountPrompt => 'Belum punya akun?';

  @override
  String get haveAccountPrompt => 'Sudah punya akun?';

  @override
  String get emailLabel => 'Email';

  @override
  String get usernameLabel => 'Nama pengguna';

  @override
  String get passwordLabel => 'Kata sandi';

  @override
  String get showPassword => 'Tampilkan kata sandi';

  @override
  String get hidePassword => 'Sembunyikan kata sandi';

  @override
  String get emailRequired => 'Email wajib diisi.';

  @override
  String get emailInvalid => 'Email tidak valid.';

  @override
  String get passwordRequired => 'Kata sandi wajib diisi.';

  @override
  String get passwordRule => 'Minimal 8 karakter, dengan huruf dan angka.';

  @override
  String get usernameRule => 'Minimal 3 karakter.';

  @override
  String get sessionExpired => 'Sesi berakhir. Masuk lagi untuk melanjutkan.';

  @override
  String get mapTitle => 'Peta';

  @override
  String get mapLoadFailed => 'Gagal memuat peta';

  @override
  String get loadingPlaces => 'Memuat tempat…';

  @override
  String get noPhotosInArea => 'Belum ada foto di area ini';

  @override
  String placesInArea(int count) {
    return '$count tempat di area ini';
  }

  @override
  String photoCount(int count) {
    return '$count foto';
  }

  @override
  String get savePlace => 'Simpan tempat';

  @override
  String get unsavePlace => 'Batal simpan tempat';

  @override
  String get saveChangeFailed => 'Perubahan gagal disimpan. Coba lagi.';

  @override
  String get placeLoadFailed => 'Tempat ini gagal dimuat.';

  @override
  String get noPhotosAtPlace => 'Belum ada foto di tempat ini.';

  @override
  String openPlaceSemantics(String action, String name, String line) {
    return '$action $name, $line';
  }

  @override
  String rankPlaceSemantics(int rank, String name, String line) {
    return 'Peringkat $rank, $name, $line';
  }

  @override
  String get undatedTitle => 'Tanpa tanggal';

  @override
  String get chapterUndatedSemantics => 'Bab tanpa tanggal';

  @override
  String chapterYearSemantics(int year) {
    return 'Bab $year';
  }

  @override
  String photoUndatedSemantics(String name) {
    return '$name tanpa tanggal';
  }

  @override
  String photoDatedSemantics(String name, String date) {
    return '$name $date';
  }

  @override
  String yearSemantics(int year) {
    return 'Tahun $year';
  }

  @override
  String get dateUnknown => 'Tanggal tidak diketahui';

  @override
  String takenAtLine(String day, String clock) {
    return 'Diambil $day pukul $clock';
  }

  @override
  String uploadedOnLine(String day) {
    return 'diunggah $day';
  }

  @override
  String photoPositionSemantics(int position, int count, String captured) {
    return 'Foto $position dari $count, $captured';
  }

  @override
  String get photoLoadFailed => 'Foto ini gagal dimuat.';

  @override
  String get commentSendFailed => 'Komentar belum terkirim. Coba lagi.';

  @override
  String commentCount(int count) {
    return '$count komentar';
  }

  @override
  String get commentsLoadFailed => 'Komentar gagal dimuat.';

  @override
  String get noCommentsYet =>
      'Belum ada komentar. Tulis yang pertama di bawah.';

  @override
  String get writeCommentHint => 'Tulis komentar…';

  @override
  String get sendComment => 'Kirim komentar';

  @override
  String get cameraPermissionError =>
      'Kamera tidak bisa dibuka. Periksa izin kamera di pengaturan HP.';

  @override
  String get galleryPermissionError =>
      'Galeri tidak bisa dibuka. Periksa izin foto di pengaturan HP.';

  @override
  String photoAddedToPlace(String place) {
    return 'Foto masuk ke $place';
  }

  @override
  String get viewAction => 'Lihat';

  @override
  String get newPhotoTitle => 'Foto baru';

  @override
  String get captureDateFromPhotoHint => 'Tanggal ambilnya dibaca dari foto';

  @override
  String get captionOptionalLabel => 'Keterangan (opsional)';

  @override
  String get demoUploadNote =>
      'Tanpa akun, foto ini hanya tersimpan di HP ini.';

  @override
  String get publicUploadNote =>
      'Semua pengguna TepiLog bisa melihat foto ini.';

  @override
  String get leaveStoringTitle => 'Tutup halaman ini?';

  @override
  String get leaveStoringBody =>
      'Fotonya sudah terkirim dan mungkin tetap tersimpan.';

  @override
  String get waitAction => 'Tunggu';

  @override
  String get leaveUploadingTitle => 'Batalkan unggahan?';

  @override
  String get leaveLostDetailsBody => 'Tempat dan keterangannya ikut hilang.';

  @override
  String get keepUploading => 'Lanjut mengunggah';

  @override
  String get cancelUploadAction => 'Batalkan';

  @override
  String get leaveDiscardTitle => 'Buang foto ini?';

  @override
  String get leaveRepickBody => 'Kamu perlu memilih fotonya lagi.';

  @override
  String get keepEditing => 'Lanjut mengisi';

  @override
  String get discardAction => 'Buang';

  @override
  String get galleryTitle => 'Galeri';

  @override
  String get gallerySubtitle => 'Pilih foto yang sudah ada';

  @override
  String get cameraTitle => 'Kamera';

  @override
  String get cameraSubtitle => 'Ambil foto sekarang';

  @override
  String get changePhoto => 'Ganti foto';

  @override
  String get photoToUploadSemantics => 'Foto yang akan diunggah';

  @override
  String get readingPhotoDate => 'Membaca tanggal foto…';

  @override
  String get undatedPhotoNote =>
      'Foto ini tidak menyimpan tanggal ambil, jadi masuk ke bab “Tanpa tanggal”.';

  @override
  String get choosePlaceTitle => 'Pilih tempat';

  @override
  String get choosePlaceSubtitle => 'Di mana foto ini diambil?';

  @override
  String get newPlaceLabel => 'Tempat baru';

  @override
  String get firstPhotoAtPlace => 'Foto pertama di tempat ini';

  @override
  String joinsOtherPhotos(int count) {
    return 'Bergabung dengan $count foto lain';
  }

  @override
  String chosenPlaceSemantics(String title, String line) {
    return 'Tempat: $title. $line. Ketuk untuk mengganti';
  }

  @override
  String get savingPhoto => 'Menyimpan foto';

  @override
  String get savingPhotoEllipsis => 'Menyimpan foto…';

  @override
  String get uploadingPhoto => 'Mengunggah foto';

  @override
  String uploadingPercent(int percent) {
    return 'Mengunggah $percent%';
  }

  @override
  String get uploadAction => 'Unggah';

  @override
  String get uploadUnreadablePhoto =>
      'Foto ini tidak bisa dibaca. Coba pilih foto lain.';

  @override
  String get uploadTooLargePhoto =>
      'Foto ini terlalu besar. Coba pilih foto lain.';

  @override
  String get uploadServerProblem =>
      'Server sedang bermasalah. Foto dan isiannya masih ada di sini.';

  @override
  String get uploadInterrupted =>
      'Unggahan terputus. Foto dan isiannya masih ada di sini.';

  @override
  String get searchPlaceHint => 'Cari tempat';

  @override
  String get searchingSemantics => 'Mencari';

  @override
  String get searchMinChars => 'Tulis minimal 2 huruf dari nama tempatnya.';

  @override
  String get searchingEllipsis => 'Mencari…';

  @override
  String searchFailed(String reason) {
    return 'Pencarian gagal. $reason';
  }

  @override
  String noPlaceNamed(String query) {
    return 'Tidak ada tempat bernama “$query”.';
  }

  @override
  String get dontKnowName => 'Tidak tahu namanya?';

  @override
  String get notInList => 'Tidak ada di daftar?';

  @override
  String get markSpotOnMap => 'Tandai titiknya di peta';

  @override
  String get checkingSpotTitle => 'Memeriksa titik ini';

  @override
  String get checkingSpotBody => 'Mencari tempat di dekatnya.';

  @override
  String get cannotCheckSpotTitle => 'Titik ini belum bisa diperiksa';

  @override
  String get newPlacePrompt =>
      'Belum ada tempat di titik ini. Beri nama supaya orang lain bisa menemukannya.';

  @override
  String get photoJoinsThisPlace => 'Fotomu masuk ke tempat ini.';

  @override
  String spotNearExistingPlace(int meters, String place) {
    return 'Titik ini $meters m dari $place, jadi fotomu masuk ke sana.';
  }

  @override
  String get thisPlacePronoun => 'tempat ini';

  @override
  String get placeNameLabel => 'Nama tempat';

  @override
  String get useThisPlace => 'Pakai tempat ini';

  @override
  String get moveSpotHint => 'Geser atau ketuk peta untuk memindahkan titik';

  @override
  String get noPhotosYet => 'Belum ada foto';

  @override
  String get photoPinSemantics => 'Titik foto, di tengah peta';

  @override
  String get nudgeNorth => 'utara';

  @override
  String get nudgeSouth => 'selatan';

  @override
  String get nudgeEast => 'timur';

  @override
  String get nudgeWest => 'barat';

  @override
  String nudgePinAction(int meters, String direction) {
    return 'Geser $meters meter ke $direction';
  }

  @override
  String joinedLine(String since) {
    return 'Bergabung $since';
  }

  @override
  String photosAcrossPlaces(int photos, int places) {
    return '$photos foto di $places tempat';
  }

  @override
  String countAndJoined(String count, String since) {
    return '$count · bergabung $since';
  }

  @override
  String get settingsTooltip => 'Pengaturan';

  @override
  String get myPhotosLoadFailed => 'Fotomu gagal dimuat.';

  @override
  String get emptyProfileBody =>
      'Foto yang kamu unggah akan terkumpul di sini, dikelompokkan per tempat.';

  @override
  String get uploadFirstPhoto => 'Unggah foto pertama';

  @override
  String get savedTitle => 'Disimpan';

  @override
  String get noSavedPlaces => 'Belum ada tempat yang disimpan';

  @override
  String placeCount(int count) {
    return '$count tempat';
  }

  @override
  String get listLoadFailed => 'Daftar ini gagal dimuat.';

  @override
  String get emptySavedBody =>
      'Buka sebuah tempat, lalu ketuk tombol simpan di kanan atas.';

  @override
  String showFewerPhotosSemantics(String place) {
    return 'Tampilkan lebih sedikit foto $place';
  }

  @override
  String get showFewer => 'Tampilkan lebih sedikit';

  @override
  String photoOfPlacePrefix(int index, int total, String place) {
    return 'Foto $index dari $total, $place,';
  }

  @override
  String seeMorePhotosSemantics(int count, String place) {
    return 'Lihat $count foto lainnya di $place';
  }

  @override
  String savedPlacesLink(int count) {
    return '$count tempat disimpan';
  }

  @override
  String get demoPhotosLabel => 'Foto demo';

  @override
  String get softwareLicences => 'Lisensi perangkat lunak';

  @override
  String get leaveDemoMode => 'Keluar dari mode demo';

  @override
  String get signOut => 'Keluar dari akun';

  @override
  String get leaveDemoTitle => 'Keluar dari mode demo?';

  @override
  String get leaveDemoBody =>
      'Foto, komentar, dan tempat yang kamu simpan selama demo akan dihapus.';

  @override
  String get leaveAction => 'Keluar';

  @override
  String newPhotoCount(int count) {
    return '$count foto baru';
  }

  @override
  String lessThanOneKm(String photos) {
    return '$photos · kurang dari 1 km';
  }

  @override
  String distanceKm(String photos, int km) {
    return '$photos · $km km';
  }

  @override
  String get trendingTitle => 'Ramai';

  @override
  String get trendingRecentSubtitle =>
      'Foto baru 7 hari terakhir, 50 km dari tengah peta';

  @override
  String get trendingEmptySubtitle =>
      'Belum ada foto dalam 50 km dari tengah peta';

  @override
  String get trendingQuietSubtitle =>
      'Belum ada foto baru 7 hari terakhir, 50 km dari tengah peta';

  @override
  String get mostPhotosNearby => 'Foto terbanyak di sekitar sini';

  @override
  String get panMapToExplore => 'Geser peta untuk melihat daerah lain.';

  @override
  String get openMap => 'Buka Peta';

  @override
  String get notAvailableInDemo => 'Tidak tersedia di mode demo.';

  @override
  String get incorrectCredentials => 'Email atau kata sandi salah.';

  @override
  String get emailAlreadyRegistered => 'Email sudah digunakan.';

  @override
  String get usernameAlreadyTaken => 'Nama pengguna sudah digunakan.';

  @override
  String get dataAlreadyUsed => 'Data sudah digunakan.';

  @override
  String get tooManyAttempts =>
      'Terlalu banyak percobaan, coba lagi dalam beberapa menit.';

  @override
  String get tooManyRequests => 'Terlalu banyak request, coba lagi nanti.';

  @override
  String get photoMaxSize => 'Ukuran foto maksimal 10 MB.';

  @override
  String get passwordTooLong => 'Kata sandi maksimal 72 karakter.';

  @override
  String get usernameLengthRule => 'Nama pengguna 3 sampai 50 karakter.';

  @override
  String get notFoundError => 'Data tidak ditemukan.';

  @override
  String get serverRequestFailed => 'Permintaan gagal diproses. Coba lagi.';
}
