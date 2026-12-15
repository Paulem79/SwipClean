import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('fr'),
  ];

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// No description provided for @alreadySorted.
  ///
  /// In en, this message translates to:
  /// **'{title} is already sorted ✨'**
  String alreadySorted(String title);

  /// No description provided for @sortAgainQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you want to go through it again?'**
  String get sortAgainQuestion;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @sortAgain.
  ///
  /// In en, this message translates to:
  /// **'Sort again'**
  String get sortAgain;

  /// No description provided for @pendingReview.
  ///
  /// In en, this message translates to:
  /// **'{count} to delete — review'**
  String pendingReview(int count);

  /// No description provided for @toDelete.
  ///
  /// In en, this message translates to:
  /// **'To delete'**
  String get toDelete;

  /// No description provided for @needAccess.
  ///
  /// In en, this message translates to:
  /// **'SwipClean needs access to your photos and videos.\nEverything stays on your phone.'**
  String get needAccess;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @noPhotos.
  ///
  /// In en, this message translates to:
  /// **'No photos found.'**
  String get noPhotos;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @limitedTitle.
  ///
  /// In en, this message translates to:
  /// **'Limited access to some photos'**
  String get limitedTitle;

  /// No description provided for @limitedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap here to allow all'**
  String get limitedSubtitle;

  /// No description provided for @onThisDay.
  ///
  /// In en, this message translates to:
  /// **'On this day'**
  String get onThisDay;

  /// No description provided for @recents.
  ///
  /// In en, this message translates to:
  /// **'Recents'**
  String get recents;

  /// No description provided for @fileCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String fileCount(int count);

  /// No description provided for @sortedProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} sorted'**
  String sortedProgress(int done, int total);

  /// No description provided for @thrownSoFar.
  ///
  /// In en, this message translates to:
  /// **'🎉 {count, plural, =1{1 file} other{{count} files}} thrown away · {size} so far'**
  String thrownSoFar(int count, String size);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @stampKeep.
  ///
  /// In en, this message translates to:
  /// **'KEEP'**
  String get stampKeep;

  /// No description provided for @stampDelete.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get stampDelete;

  /// No description provided for @videoLabel.
  ///
  /// In en, this message translates to:
  /// **'Video · {duration}'**
  String videoLabel(String duration);

  /// No description provided for @previewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Preview unavailable'**
  String get previewUnavailable;

  /// No description provided for @playbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Can’t play this video'**
  String get playbackFailed;

  /// No description provided for @nothingToDelete.
  ///
  /// In en, this message translates to:
  /// **'🏆\nAll kept, nothing to delete!'**
  String get nothingToDelete;

  /// No description provided for @lastLook.
  ///
  /// In en, this message translates to:
  /// **'One last look: tap a photo to save it.'**
  String get lastLook;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backHome;

  /// No description provided for @oneMoment.
  ///
  /// In en, this message translates to:
  /// **'One moment…'**
  String get oneMoment;

  /// No description provided for @deleteSelection.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} · {size}'**
  String deleteSelection(int count, String size);

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String failed(String error);

  /// No description provided for @wellDone.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get wellDone;

  /// No description provided for @trashInfo.
  ///
  /// In en, this message translates to:
  /// **'They stay in Android’s trash for 30 days.\nEmpty it to free the space right away.'**
  String get trashInfo;

  /// No description provided for @sinceStart.
  ///
  /// In en, this message translates to:
  /// **'All time: {files}, {size}'**
  String sinceStart(String files, String size);

  /// No description provided for @seeTrash.
  ///
  /// In en, this message translates to:
  /// **'Open trash'**
  String get seeTrash;

  /// No description provided for @trashEmpty.
  ///
  /// In en, this message translates to:
  /// **'🧹\nTrash is empty'**
  String get trashEmpty;

  /// No description provided for @trashHint.
  ///
  /// In en, this message translates to:
  /// **'Tap items to act on only some of them'**
  String get trashHint;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @restoreAll.
  ///
  /// In en, this message translates to:
  /// **'Restore all'**
  String get restoreAll;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @erase.
  ///
  /// In en, this message translates to:
  /// **'Erase {size}'**
  String erase(String size);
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
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
