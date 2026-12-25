// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navMap => 'Map';

  @override
  String get navTrending => 'Trending';

  @override
  String get navUpload => 'Upload';

  @override
  String get navProfile => 'Me';

  @override
  String get demoBanner => 'Demo mode · local data · photos © Tomorrow';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get loading => 'Loading';

  @override
  String get processing => 'Processing';

  @override
  String get unnamedPlace => 'Unnamed place';

  @override
  String get openAction => 'Open';

  @override
  String get chooseAction => 'Choose';

  @override
  String get userFallback => 'user';

  @override
  String get photoLabel => 'Photo';

  @override
  String get checkConnectionRetry => 'Check your connection, then try again.';

  @override
  String get serverTroubleRetry =>
      'The server is having trouble. Try again in a moment.';

  @override
  String get serverUnreachable => 'Can\'t reach the server';

  @override
  String get serverUnreachableFull =>
      'Can\'t reach the server. Check your connection, then try again.';

  @override
  String get appErrorRetry => 'Something went wrong in the app. Try again.';

  @override
  String get reloading => 'Reloading…';

  @override
  String get reloadFailed => 'Couldn\'t reload.';

  @override
  String get connectingToServer => 'Connecting to server';

  @override
  String get tryWithoutAccountFirst => 'Try without an account first';

  @override
  String get tryWithoutAccount => 'Try without an account';

  @override
  String wakeUsuallyOneMin(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Usually about 1 minute. $seconds seconds elapsed.',
      one: 'Usually about 1 minute. 1 second elapsed.',
    );
    return '$_temp0';
  }

  @override
  String wakeLongerThanUsual(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Taking longer than usual. $seconds seconds elapsed.',
      one: 'Taking longer than usual. 1 second elapsed.',
    );
    return '$_temp0';
  }

  @override
  String get welcomeTagline => 'Every place tells its own story across time.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInSubtitle => 'Continue your photo archive';

  @override
  String get signUp => 'Sign up';

  @override
  String get createAccount => 'Create account';

  @override
  String get createAccountSubtitle => 'To upload photos and save places';

  @override
  String get noAccountPrompt => 'Don\'t have an account?';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get emailLabel => 'Email';

  @override
  String get usernameLabel => 'Username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get emailRequired => 'Email is required.';

  @override
  String get emailInvalid => 'Invalid email address.';

  @override
  String get passwordRequired => 'Password is required.';

  @override
  String get passwordRule => 'At least 8 characters, with letters and numbers.';

  @override
  String get usernameRule => 'At least 3 characters.';

  @override
  String get sessionExpired => 'Session expired. Sign in again to continue.';

  @override
  String get mapTitle => 'Map';

  @override
  String get mapLoadFailed => 'Couldn\'t load map';

  @override
  String get loadingPlaces => 'Loading places…';

  @override
  String get noPhotosInArea => 'No photos in this area yet';

  @override
  String placesInArea(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places in this area',
      one: '1 place in this area',
    );
    return '$_temp0';
  }

  @override
  String photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get savePlace => 'Save place';

  @override
  String get unsavePlace => 'Remove saved place';

  @override
  String get saveChangeFailed => 'Couldn\'t save changes. Try again.';

  @override
  String get placeLoadFailed => 'Couldn\'t load this place.';

  @override
  String get noPhotosAtPlace => 'No photos at this place yet.';

  @override
  String openPlaceSemantics(String action, String name, String line) {
    return '$action $name, $line';
  }

  @override
  String rankPlaceSemantics(int rank, String name, String line) {
    return 'Rank $rank, $name, $line';
  }

  @override
  String get undatedTitle => 'Undated';

  @override
  String get chapterUndatedSemantics => 'Undated chapter';

  @override
  String chapterYearSemantics(int year) {
    return 'Chapter $year';
  }

  @override
  String photoUndatedSemantics(String name) {
    return '$name undated';
  }

  @override
  String photoDatedSemantics(String name, String date) {
    return '$name $date';
  }

  @override
  String yearSemantics(int year) {
    return 'Year $year';
  }

  @override
  String get dateUnknown => 'Date unknown';

  @override
  String takenAtLine(String day, String clock) {
    return 'Taken $day at $clock';
  }

  @override
  String uploadedOnLine(String day) {
    return 'uploaded $day';
  }

  @override
  String photoPositionSemantics(int position, int count, String captured) {
    return 'Photo $position of $count, $captured';
  }

  @override
  String get photoLoadFailed => 'Couldn\'t load this photo.';

  @override
  String get commentSendFailed => 'Couldn\'t send comment. Try again.';

  @override
  String commentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
    );
    return '$_temp0';
  }

  @override
  String get commentsLoadFailed => 'Couldn\'t load comments.';

  @override
  String get noCommentsYet => 'No comments yet. Write the first one below.';

  @override
  String get writeCommentHint => 'Write a comment…';

  @override
  String get sendComment => 'Send comment';

  @override
  String get cameraPermissionError =>
      'Couldn\'t open camera. Check camera permission in phone settings.';

  @override
  String get galleryPermissionError =>
      'Couldn\'t open gallery. Check photo permission in phone settings.';

  @override
  String photoAddedToPlace(String place) {
    return 'Photo added to $place';
  }

  @override
  String get viewAction => 'View';

  @override
  String get newPhotoTitle => 'New photo';

  @override
  String get captureDateFromPhotoHint => 'Capture date is read from the photo';

  @override
  String get captionOptionalLabel => 'Caption (optional)';

  @override
  String get demoUploadNote =>
      'Without an account, this photo stays only on this phone.';

  @override
  String get publicUploadNote => 'All TepiLog users can see this photo.';

  @override
  String get leaveStoringTitle => 'Close this page?';

  @override
  String get leaveStoringBody =>
      'The photo was already sent and may still be saved.';

  @override
  String get waitAction => 'Wait';

  @override
  String get leaveUploadingTitle => 'Cancel upload?';

  @override
  String get leaveLostDetailsBody => 'The place and caption will be lost too.';

  @override
  String get keepUploading => 'Keep uploading';

  @override
  String get cancelUploadAction => 'Cancel upload';

  @override
  String get leaveDiscardTitle => 'Discard this photo?';

  @override
  String get leaveRepickBody => 'You\'ll need to choose the photo again.';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get discardAction => 'Discard';

  @override
  String get galleryTitle => 'Gallery';

  @override
  String get gallerySubtitle => 'Choose an existing photo';

  @override
  String get cameraTitle => 'Camera';

  @override
  String get cameraSubtitle => 'Take a photo now';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get photoToUploadSemantics => 'Photo to upload';

  @override
  String get readingPhotoDate => 'Reading photo date…';

  @override
  String get undatedPhotoNote =>
      'This photo has no capture date, so it will go into the “Undated” chapter.';

  @override
  String get choosePlaceTitle => 'Choose place';

  @override
  String get choosePlaceSubtitle => 'Where was this photo taken?';

  @override
  String get newPlaceLabel => 'New place';

  @override
  String get firstPhotoAtPlace => 'First photo at this place';

  @override
  String joinsOtherPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Joins $count other photos',
      one: 'Joins 1 other photo',
    );
    return '$_temp0';
  }

  @override
  String chosenPlaceSemantics(String title, String line) {
    return 'Place: $title. $line. Tap to change';
  }

  @override
  String get savingPhoto => 'Saving photo';

  @override
  String get savingPhotoEllipsis => 'Saving photo…';

  @override
  String get uploadingPhoto => 'Uploading photo';

  @override
  String uploadingPercent(int percent) {
    return 'Uploading $percent%';
  }

  @override
  String get uploadAction => 'Upload';

  @override
  String get uploadUnreadablePhoto =>
      'Couldn\'t read this photo. Try choosing another one.';

  @override
  String get uploadTooLargePhoto =>
      'This photo is too large. Try choosing another one.';

  @override
  String get uploadServerProblem =>
      'The server is having trouble. Your photo and details are still here.';

  @override
  String get uploadInterrupted =>
      'Upload interrupted. Your photo and details are still here.';

  @override
  String get searchPlaceHint => 'Search places';

  @override
  String get searchingSemantics => 'Searching';

  @override
  String get searchMinChars => 'Type at least 2 letters of the place name.';

  @override
  String get searchingEllipsis => 'Searching…';

  @override
  String searchFailed(String reason) {
    return 'Search failed. $reason';
  }

  @override
  String noPlaceNamed(String query) {
    return 'No place named “$query”.';
  }

  @override
  String get dontKnowName => 'Don\'t know the name?';

  @override
  String get notInList => 'Not on the list?';

  @override
  String get markSpotOnMap => 'Mark the spot on the map';

  @override
  String get checkingSpotTitle => 'Checking this spot';

  @override
  String get checkingSpotBody => 'Looking for nearby places.';

  @override
  String get cannotCheckSpotTitle => 'Couldn\'t check this spot';

  @override
  String get newPlacePrompt =>
      'No place here yet. Name it so others can find it.';

  @override
  String get photoJoinsThisPlace => 'Your photo joins this place.';

  @override
  String spotNearExistingPlace(int meters, String place) {
    return 'This spot is $meters m from $place, so your photo joins it.';
  }

  @override
  String get thisPlacePronoun => 'this place';

  @override
  String get placeNameLabel => 'Place name';

  @override
  String get useThisPlace => 'Use this place';

  @override
  String get moveSpotHint => 'Drag or tap the map to move the pin';

  @override
  String get noPhotosYet => 'No photos yet';

  @override
  String get photoPinSemantics => 'Photo pin, at the centre of the map';

  @override
  String get nudgeNorth => 'north';

  @override
  String get nudgeSouth => 'south';

  @override
  String get nudgeEast => 'east';

  @override
  String get nudgeWest => 'west';

  @override
  String nudgePinAction(int meters, String direction) {
    return 'Move $meters metres $direction';
  }

  @override
  String joinedLine(String since) {
    return 'Joined $since';
  }

  @override
  String photosAcrossPlaces(int photos, int places) {
    String _temp0 = intl.Intl.pluralLogic(
      photos,
      locale: localeName,
      other: '$photos photos',
      one: '1 photo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      places,
      locale: localeName,
      other: '$places places',
      one: '1 place',
    );
    return '$_temp0 across $_temp1';
  }

  @override
  String countAndJoined(String count, String since) {
    return '$count · joined $since';
  }

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get myPhotosLoadFailed => 'Couldn\'t load your photos.';

  @override
  String get emptyProfileBody =>
      'Photos you upload will appear here, grouped by place.';

  @override
  String get uploadFirstPhoto => 'Upload your first photo';

  @override
  String get savedTitle => 'Saved';

  @override
  String get noSavedPlaces => 'No saved places yet';

  @override
  String placeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get listLoadFailed => 'Couldn\'t load this list.';

  @override
  String get emptySavedBody =>
      'Open a place, then tap the save button in the top right.';

  @override
  String showFewerPhotosSemantics(String place) {
    return 'Show fewer photos of $place';
  }

  @override
  String get showFewer => 'Show fewer';

  @override
  String photoOfPlacePrefix(int index, int total, String place) {
    return 'Photo $index of $total, $place,';
  }

  @override
  String seeMorePhotosSemantics(int count, String place) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See $count more photos at $place',
      one: 'See 1 more photo at $place',
    );
    return '$_temp0';
  }

  @override
  String savedPlacesLink(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved places',
      one: '1 saved place',
    );
    return '$_temp0';
  }

  @override
  String get demoPhotosLabel => 'Demo photos';

  @override
  String get softwareLicences => 'Software licences';

  @override
  String get leaveDemoMode => 'Leave demo mode';

  @override
  String get signOut => 'Sign out';

  @override
  String get leaveDemoTitle => 'Leave demo mode?';

  @override
  String get leaveDemoBody =>
      'Photos, comments, and places you saved during the demo will be deleted.';

  @override
  String get leaveAction => 'Leave';

  @override
  String newPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new photos',
      one: '1 new photo',
    );
    return '$_temp0';
  }

  @override
  String lessThanOneKm(String photos) {
    return '$photos · under 1 km';
  }

  @override
  String distanceKm(String photos, int km) {
    return '$photos · $km km';
  }

  @override
  String get trendingTitle => 'Trending';

  @override
  String get trendingRecentSubtitle =>
      'New photos in the last 7 days, within 50 km of the map centre';

  @override
  String get trendingEmptySubtitle =>
      'No photos within 50 km of the map centre';

  @override
  String get trendingQuietSubtitle =>
      'No new photos in the last 7 days, within 50 km of the map centre';

  @override
  String get mostPhotosNearby => 'Most photos nearby';

  @override
  String get panMapToExplore => 'Pan the map to explore another area.';

  @override
  String get openMap => 'Open Map';

  @override
  String get notAvailableInDemo => 'Not available in demo mode.';

  @override
  String get incorrectCredentials => 'Incorrect email or password.';

  @override
  String get emailAlreadyRegistered => 'This email is already in use.';

  @override
  String get usernameAlreadyTaken => 'This username is already taken.';

  @override
  String get dataAlreadyUsed => 'This information is already in use.';

  @override
  String get tooManyAttempts =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get tooManyRequests => 'Too many requests. Try again later.';

  @override
  String get photoMaxSize => 'Photos can be at most 10 MB.';

  @override
  String get passwordTooLong => 'Password can be at most 72 characters.';

  @override
  String get usernameLengthRule => 'Username must be 3 to 50 characters.';

  @override
  String get notFoundError => 'Not found.';

  @override
  String get serverRequestFailed =>
      'Request couldn\'t be completed. Try again.';
}
