import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get navTrending;

  /// No description provided for @navUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get navUpload;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navProfile;

  /// No description provided for @demoBanner.
  ///
  /// In en, this message translates to:
  /// **'Demo mode · local data · photos © Tomorrow'**
  String get demoBanner;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @unnamedPlace.
  ///
  /// In en, this message translates to:
  /// **'Unnamed place'**
  String get unnamedPlace;

  /// No description provided for @openAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openAction;

  /// No description provided for @chooseAction.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get chooseAction;

  /// No description provided for @userFallback.
  ///
  /// In en, this message translates to:
  /// **'user'**
  String get userFallback;

  /// No description provided for @photoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoLabel;

  /// No description provided for @checkConnectionRetry.
  ///
  /// In en, this message translates to:
  /// **'Check your connection, then try again.'**
  String get checkConnectionRetry;

  /// No description provided for @serverTroubleRetry.
  ///
  /// In en, this message translates to:
  /// **'The server is having trouble. Try again in a moment.'**
  String get serverTroubleRetry;

  /// No description provided for @serverUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server'**
  String get serverUnreachable;

  /// No description provided for @serverUnreachableFull.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection, then try again.'**
  String get serverUnreachableFull;

  /// No description provided for @appErrorRetry.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong in the app. Try again.'**
  String get appErrorRetry;

  /// No description provided for @reloading.
  ///
  /// In en, this message translates to:
  /// **'Reloading…'**
  String get reloading;

  /// No description provided for @reloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reload.'**
  String get reloadFailed;

  /// No description provided for @connectingToServer.
  ///
  /// In en, this message translates to:
  /// **'Connecting to server'**
  String get connectingToServer;

  /// No description provided for @tryWithoutAccountFirst.
  ///
  /// In en, this message translates to:
  /// **'Try without an account first'**
  String get tryWithoutAccountFirst;

  /// No description provided for @tryWithoutAccount.
  ///
  /// In en, this message translates to:
  /// **'Try without an account'**
  String get tryWithoutAccount;

  /// No description provided for @wakeUsuallyOneMin.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Usually about 1 minute. 1 second elapsed.} other{Usually about 1 minute. {seconds} seconds elapsed.}}'**
  String wakeUsuallyOneMin(int seconds);

  /// No description provided for @wakeLongerThanUsual.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Taking longer than usual. 1 second elapsed.} other{Taking longer than usual. {seconds} seconds elapsed.}}'**
  String wakeLongerThanUsual(int seconds);

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Every place tells its own story across time.'**
  String get welcomeTagline;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Continue your photo archive'**
  String get signInSubtitle;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'To upload photos and save places'**
  String get createAccountSubtitle;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccountPrompt;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccountPrompt;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address.'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// No description provided for @passwordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters, with letters and numbers.'**
  String get passwordRule;

  /// No description provided for @usernameRule.
  ///
  /// In en, this message translates to:
  /// **'At least 3 characters.'**
  String get usernameRule;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Sign in again to continue.'**
  String get sessionExpired;

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapTitle;

  /// No description provided for @mapLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load map'**
  String get mapLoadFailed;

  /// No description provided for @loadingPlaces.
  ///
  /// In en, this message translates to:
  /// **'Loading places…'**
  String get loadingPlaces;

  /// No description provided for @noPhotosInArea.
  ///
  /// In en, this message translates to:
  /// **'No photos in this area yet'**
  String get noPhotosInArea;

  /// No description provided for @placesInArea.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place in this area} other{{count} places in this area}}'**
  String placesInArea(int count);

  /// No description provided for @photoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String photoCount(int count);

  /// No description provided for @savePlace.
  ///
  /// In en, this message translates to:
  /// **'Save place'**
  String get savePlace;

  /// No description provided for @unsavePlace.
  ///
  /// In en, this message translates to:
  /// **'Remove saved place'**
  String get unsavePlace;

  /// No description provided for @saveChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save changes. Try again.'**
  String get saveChangeFailed;

  /// No description provided for @placeLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this place.'**
  String get placeLoadFailed;

  /// No description provided for @noPhotosAtPlace.
  ///
  /// In en, this message translates to:
  /// **'No photos at this place yet.'**
  String get noPhotosAtPlace;

  /// No description provided for @openPlaceSemantics.
  ///
  /// In en, this message translates to:
  /// **'{action} {name}, {line}'**
  String openPlaceSemantics(String action, String name, String line);

  /// No description provided for @rankPlaceSemantics.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}, {name}, {line}'**
  String rankPlaceSemantics(int rank, String name, String line);

  /// No description provided for @undatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Undated'**
  String get undatedTitle;

  /// No description provided for @chapterUndatedSemantics.
  ///
  /// In en, this message translates to:
  /// **'Undated chapter'**
  String get chapterUndatedSemantics;

  /// No description provided for @chapterYearSemantics.
  ///
  /// In en, this message translates to:
  /// **'Chapter {year}'**
  String chapterYearSemantics(int year);

  /// No description provided for @photoUndatedSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name} undated'**
  String photoUndatedSemantics(String name);

  /// No description provided for @photoDatedSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name} {date}'**
  String photoDatedSemantics(String name, String date);

  /// No description provided for @yearSemantics.
  ///
  /// In en, this message translates to:
  /// **'Year {year}'**
  String yearSemantics(int year);

  /// No description provided for @dateUnknown.
  ///
  /// In en, this message translates to:
  /// **'Date unknown'**
  String get dateUnknown;

  /// No description provided for @takenAtLine.
  ///
  /// In en, this message translates to:
  /// **'Taken {day} at {clock}'**
  String takenAtLine(String day, String clock);

  /// No description provided for @uploadedOnLine.
  ///
  /// In en, this message translates to:
  /// **'uploaded {day}'**
  String uploadedOnLine(String day);

  /// No description provided for @photoPositionSemantics.
  ///
  /// In en, this message translates to:
  /// **'Photo {position} of {count}, {captured}'**
  String photoPositionSemantics(int position, int count, String captured);

  /// No description provided for @photoLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this photo.'**
  String get photoLoadFailed;

  /// No description provided for @commentSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send comment. Try again.'**
  String get commentSendFailed;

  /// No description provided for @commentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 comment} other{{count} comments}}'**
  String commentCount(int count);

  /// No description provided for @commentsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load comments.'**
  String get commentsLoadFailed;

  /// No description provided for @noCommentsYet.
  ///
  /// In en, this message translates to:
  /// **'No comments yet. Write the first one below.'**
  String get noCommentsYet;

  /// No description provided for @writeCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment…'**
  String get writeCommentHint;

  /// No description provided for @sendComment.
  ///
  /// In en, this message translates to:
  /// **'Send comment'**
  String get sendComment;

  /// No description provided for @cameraPermissionError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open camera. Check camera permission in phone settings.'**
  String get cameraPermissionError;

  /// No description provided for @galleryPermissionError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open gallery. Check photo permission in phone settings.'**
  String get galleryPermissionError;

  /// No description provided for @photoAddedToPlace.
  ///
  /// In en, this message translates to:
  /// **'Photo added to {place}'**
  String photoAddedToPlace(String place);

  /// No description provided for @viewAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewAction;

  /// No description provided for @newPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'New photo'**
  String get newPhotoTitle;

  /// No description provided for @captureDateFromPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Capture date is read from the photo'**
  String get captureDateFromPhotoHint;

  /// No description provided for @captionOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Caption (optional)'**
  String get captionOptionalLabel;

  /// No description provided for @demoUploadNote.
  ///
  /// In en, this message translates to:
  /// **'Without an account, this photo stays only on this phone.'**
  String get demoUploadNote;

  /// No description provided for @publicUploadNote.
  ///
  /// In en, this message translates to:
  /// **'All TepiLog users can see this photo.'**
  String get publicUploadNote;

  /// No description provided for @leaveStoringTitle.
  ///
  /// In en, this message translates to:
  /// **'Close this page?'**
  String get leaveStoringTitle;

  /// No description provided for @leaveStoringBody.
  ///
  /// In en, this message translates to:
  /// **'The photo was already sent and may still be saved.'**
  String get leaveStoringBody;

  /// No description provided for @waitAction.
  ///
  /// In en, this message translates to:
  /// **'Wait'**
  String get waitAction;

  /// No description provided for @leaveUploadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel upload?'**
  String get leaveUploadingTitle;

  /// No description provided for @leaveLostDetailsBody.
  ///
  /// In en, this message translates to:
  /// **'The place and caption will be lost too.'**
  String get leaveLostDetailsBody;

  /// No description provided for @keepUploading.
  ///
  /// In en, this message translates to:
  /// **'Keep uploading'**
  String get keepUploading;

  /// No description provided for @cancelUploadAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel upload'**
  String get cancelUploadAction;

  /// No description provided for @leaveDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this photo?'**
  String get leaveDiscardTitle;

  /// No description provided for @leaveRepickBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to choose the photo again.'**
  String get leaveRepickBody;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @discardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardAction;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get galleryTitle;

  /// No description provided for @gallerySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an existing photo'**
  String get gallerySubtitle;

  /// No description provided for @cameraTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraTitle;

  /// No description provided for @cameraSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a photo now'**
  String get cameraSubtitle;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @photoToUploadSemantics.
  ///
  /// In en, this message translates to:
  /// **'Photo to upload'**
  String get photoToUploadSemantics;

  /// No description provided for @readingPhotoDate.
  ///
  /// In en, this message translates to:
  /// **'Reading photo date…'**
  String get readingPhotoDate;

  /// No description provided for @undatedPhotoNote.
  ///
  /// In en, this message translates to:
  /// **'This photo has no capture date, so it will go into the “Undated” chapter.'**
  String get undatedPhotoNote;

  /// No description provided for @choosePlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose place'**
  String get choosePlaceTitle;

  /// No description provided for @choosePlaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where was this photo taken?'**
  String get choosePlaceSubtitle;

  /// No description provided for @newPlaceLabel.
  ///
  /// In en, this message translates to:
  /// **'New place'**
  String get newPlaceLabel;

  /// No description provided for @firstPhotoAtPlace.
  ///
  /// In en, this message translates to:
  /// **'First photo at this place'**
  String get firstPhotoAtPlace;

  /// No description provided for @joinsOtherPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Joins 1 other photo} other{Joins {count} other photos}}'**
  String joinsOtherPhotos(int count);

  /// No description provided for @chosenPlaceSemantics.
  ///
  /// In en, this message translates to:
  /// **'Place: {title}. {line}. Tap to change'**
  String chosenPlaceSemantics(String title, String line);

  /// No description provided for @savingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Saving photo'**
  String get savingPhoto;

  /// No description provided for @savingPhotoEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Saving photo…'**
  String get savingPhotoEllipsis;

  /// No description provided for @uploadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo'**
  String get uploadingPhoto;

  /// No description provided for @uploadingPercent.
  ///
  /// In en, this message translates to:
  /// **'Uploading {percent}%'**
  String uploadingPercent(int percent);

  /// No description provided for @uploadAction.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get uploadAction;

  /// No description provided for @uploadUnreadablePhoto.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this photo. Try choosing another one.'**
  String get uploadUnreadablePhoto;

  /// No description provided for @uploadTooLargePhoto.
  ///
  /// In en, this message translates to:
  /// **'This photo is too large. Try choosing another one.'**
  String get uploadTooLargePhoto;

  /// No description provided for @uploadServerProblem.
  ///
  /// In en, this message translates to:
  /// **'The server is having trouble. Your photo and details are still here.'**
  String get uploadServerProblem;

  /// No description provided for @uploadInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Upload interrupted. Your photo and details are still here.'**
  String get uploadInterrupted;

  /// No description provided for @searchPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'Search places'**
  String get searchPlaceHint;

  /// No description provided for @searchingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get searchingSemantics;

  /// No description provided for @searchMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 letters of the place name.'**
  String get searchMinChars;

  /// No description provided for @searchingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get searchingEllipsis;

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed. {reason}'**
  String searchFailed(String reason);

  /// No description provided for @noPlaceNamed.
  ///
  /// In en, this message translates to:
  /// **'No place named “{query}”.'**
  String noPlaceNamed(String query);

  /// No description provided for @dontKnowName.
  ///
  /// In en, this message translates to:
  /// **'Don\'t know the name?'**
  String get dontKnowName;

  /// No description provided for @notInList.
  ///
  /// In en, this message translates to:
  /// **'Not on the list?'**
  String get notInList;

  /// No description provided for @markSpotOnMap.
  ///
  /// In en, this message translates to:
  /// **'Mark the spot on the map'**
  String get markSpotOnMap;

  /// No description provided for @checkingSpotTitle.
  ///
  /// In en, this message translates to:
  /// **'Checking this spot'**
  String get checkingSpotTitle;

  /// No description provided for @checkingSpotBody.
  ///
  /// In en, this message translates to:
  /// **'Looking for nearby places.'**
  String get checkingSpotBody;

  /// No description provided for @cannotCheckSpotTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check this spot'**
  String get cannotCheckSpotTitle;

  /// No description provided for @newPlacePrompt.
  ///
  /// In en, this message translates to:
  /// **'No place here yet. Name it so others can find it.'**
  String get newPlacePrompt;

  /// No description provided for @photoJoinsThisPlace.
  ///
  /// In en, this message translates to:
  /// **'Your photo joins this place.'**
  String get photoJoinsThisPlace;

  /// No description provided for @spotNearExistingPlace.
  ///
  /// In en, this message translates to:
  /// **'This spot is {meters} m from {place}, so your photo joins it.'**
  String spotNearExistingPlace(int meters, String place);

  /// No description provided for @thisPlacePronoun.
  ///
  /// In en, this message translates to:
  /// **'this place'**
  String get thisPlacePronoun;

  /// No description provided for @placeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Place name'**
  String get placeNameLabel;

  /// No description provided for @useThisPlace.
  ///
  /// In en, this message translates to:
  /// **'Use this place'**
  String get useThisPlace;

  /// No description provided for @moveSpotHint.
  ///
  /// In en, this message translates to:
  /// **'Drag or tap the map to move the pin'**
  String get moveSpotHint;

  /// No description provided for @noPhotosYet.
  ///
  /// In en, this message translates to:
  /// **'No photos yet'**
  String get noPhotosYet;

  /// No description provided for @photoPinSemantics.
  ///
  /// In en, this message translates to:
  /// **'Photo pin, at the centre of the map'**
  String get photoPinSemantics;

  /// No description provided for @nudgeNorth.
  ///
  /// In en, this message translates to:
  /// **'north'**
  String get nudgeNorth;

  /// No description provided for @nudgeSouth.
  ///
  /// In en, this message translates to:
  /// **'south'**
  String get nudgeSouth;

  /// No description provided for @nudgeEast.
  ///
  /// In en, this message translates to:
  /// **'east'**
  String get nudgeEast;

  /// No description provided for @nudgeWest.
  ///
  /// In en, this message translates to:
  /// **'west'**
  String get nudgeWest;

  /// No description provided for @nudgePinAction.
  ///
  /// In en, this message translates to:
  /// **'Move {meters} metres {direction}'**
  String nudgePinAction(int meters, String direction);

  /// No description provided for @joinedLine.
  ///
  /// In en, this message translates to:
  /// **'Joined {since}'**
  String joinedLine(String since);

  /// No description provided for @photosAcrossPlaces.
  ///
  /// In en, this message translates to:
  /// **'{photos, plural, =1{1 photo} other{{photos} photos}} across {places, plural, =1{1 place} other{{places} places}}'**
  String photosAcrossPlaces(int photos, int places);

  /// No description provided for @countAndJoined.
  ///
  /// In en, this message translates to:
  /// **'{count} · joined {since}'**
  String countAndJoined(String count, String since);

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @myPhotosLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your photos.'**
  String get myPhotosLoadFailed;

  /// No description provided for @emptyProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Photos you upload will appear here, grouped by place.'**
  String get emptyProfileBody;

  /// No description provided for @uploadFirstPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload your first photo'**
  String get uploadFirstPhoto;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// No description provided for @noSavedPlaces.
  ///
  /// In en, this message translates to:
  /// **'No saved places yet'**
  String get noSavedPlaces;

  /// No description provided for @placeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String placeCount(int count);

  /// No description provided for @listLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this list.'**
  String get listLoadFailed;

  /// No description provided for @emptySavedBody.
  ///
  /// In en, this message translates to:
  /// **'Open a place, then tap the save button in the top right.'**
  String get emptySavedBody;

  /// No description provided for @showFewerPhotosSemantics.
  ///
  /// In en, this message translates to:
  /// **'Show fewer photos of {place}'**
  String showFewerPhotosSemantics(String place);

  /// No description provided for @showFewer.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get showFewer;

  /// No description provided for @photoOfPlacePrefix.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {total}, {place},'**
  String photoOfPlacePrefix(int index, int total, String place);

  /// No description provided for @seeMorePhotosSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{See 1 more photo at {place}} other{See {count} more photos at {place}}}'**
  String seeMorePhotosSemantics(int count, String place);

  /// No description provided for @savedPlacesLink.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved place} other{{count} saved places}}'**
  String savedPlacesLink(int count);

  /// No description provided for @demoPhotosLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo photos'**
  String get demoPhotosLabel;

  /// No description provided for @softwareLicences.
  ///
  /// In en, this message translates to:
  /// **'Software licences'**
  String get softwareLicences;

  /// No description provided for @leaveDemoMode.
  ///
  /// In en, this message translates to:
  /// **'Leave demo mode'**
  String get leaveDemoMode;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @leaveDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave demo mode?'**
  String get leaveDemoTitle;

  /// No description provided for @leaveDemoBody.
  ///
  /// In en, this message translates to:
  /// **'Photos, comments, and places you saved during the demo will be deleted.'**
  String get leaveDemoBody;

  /// No description provided for @leaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveAction;

  /// No description provided for @newPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new photo} other{{count} new photos}}'**
  String newPhotoCount(int count);

  /// No description provided for @lessThanOneKm.
  ///
  /// In en, this message translates to:
  /// **'{photos} · under 1 km'**
  String lessThanOneKm(String photos);

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{photos} · {km} km'**
  String distanceKm(String photos, int km);

  /// No description provided for @trendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get trendingTitle;

  /// No description provided for @trendingRecentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'New photos in the last 7 days, within 50 km of the map centre'**
  String get trendingRecentSubtitle;

  /// No description provided for @trendingEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'No photos within 50 km of the map centre'**
  String get trendingEmptySubtitle;

  /// No description provided for @trendingQuietSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No new photos in the last 7 days, within 50 km of the map centre'**
  String get trendingQuietSubtitle;

  /// No description provided for @mostPhotosNearby.
  ///
  /// In en, this message translates to:
  /// **'Most photos nearby'**
  String get mostPhotosNearby;

  /// No description provided for @panMapToExplore.
  ///
  /// In en, this message translates to:
  /// **'Pan the map to explore another area.'**
  String get panMapToExplore;

  /// No description provided for @openMap.
  ///
  /// In en, this message translates to:
  /// **'Open Map'**
  String get openMap;

  /// No description provided for @notAvailableInDemo.
  ///
  /// In en, this message translates to:
  /// **'Not available in demo mode.'**
  String get notAvailableInDemo;

  /// No description provided for @incorrectCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get incorrectCredentials;

  /// No description provided for @emailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use.'**
  String get emailAlreadyRegistered;

  /// No description provided for @usernameAlreadyTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken.'**
  String get usernameAlreadyTaken;

  /// No description provided for @dataAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'This information is already in use.'**
  String get dataAlreadyUsed;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a few minutes.'**
  String get tooManyAttempts;

  /// No description provided for @tooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again later.'**
  String get tooManyRequests;

  /// No description provided for @photoMaxSize.
  ///
  /// In en, this message translates to:
  /// **'Photos can be at most 10 MB.'**
  String get photoMaxSize;

  /// No description provided for @passwordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Password can be at most 72 characters.'**
  String get passwordTooLong;

  /// No description provided for @usernameLengthRule.
  ///
  /// In en, this message translates to:
  /// **'Username must be 3 to 50 characters.'**
  String get usernameLengthRule;

  /// No description provided for @notFoundError.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get notFoundError;

  /// No description provided for @serverRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Request couldn\'t be completed. Try again.'**
  String get serverRequestFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
