// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get trash => 'Trash';

  @override
  String alreadySorted(String title) {
    return '$title is already sorted ✨';
  }

  @override
  String get sortAgainQuestion => 'Do you want to go through it again?';

  @override
  String get no => 'No';

  @override
  String get sortAgain => 'Sort again';

  @override
  String pendingReview(int count) {
    return '$count to delete — review';
  }

  @override
  String get toDelete => 'To delete';

  @override
  String get needAccess =>
      'SwipClean needs access to your photos and videos.\nEverything stays on your phone.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get noPhotos => 'No photos found.';

  @override
  String get refresh => 'Refresh';

  @override
  String get limitedTitle => 'Limited access to some photos';

  @override
  String get limitedSubtitle => 'Tap here to allow all';

  @override
  String get onThisDay => 'On this day';

  @override
  String get recents => 'Recents';

  @override
  String fileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String sortedProgress(int done, int total) {
    return '$done / $total sorted';
  }

  @override
  String thrownSoFar(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '🎉 $_temp0 thrown away · $size so far';
  }

  @override
  String get undo => 'Undo';

  @override
  String get share => 'Share';

  @override
  String get delete => 'Delete';

  @override
  String get keep => 'Keep';

  @override
  String get stampKeep => 'KEEP';

  @override
  String get stampDelete => 'DELETE';

  @override
  String videoLabel(String duration) {
    return 'Video · $duration';
  }

  @override
  String get previewUnavailable => 'Preview unavailable';

  @override
  String get playbackFailed => 'Can’t play this video';

  @override
  String get nothingToDelete => '🏆\nAll kept, nothing to delete!';

  @override
  String get lastLook => 'One last look: tap a photo to save it.';

  @override
  String get backHome => 'Back to home';

  @override
  String get oneMoment => 'One moment…';

  @override
  String deleteSelection(int count, String size) {
    return 'Delete $count · $size';
  }

  @override
  String failed(String error) {
    return 'Something went wrong: $error';
  }

  @override
  String get wellDone => 'Well done!';

  @override
  String get trashInfo =>
      'They stay in Android’s trash for 30 days.\nEmpty it to free the space right away.';

  @override
  String sinceStart(String files, String size) {
    return 'All time: $files, $size';
  }

  @override
  String get seeTrash => 'Open trash';

  @override
  String get trashEmpty => '🧹\nTrash is empty';

  @override
  String get trashHint => 'Tap items to act on only some of them';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get restoreAll => 'Restore all';

  @override
  String get restore => 'Restore';

  @override
  String erase(String size) {
    return 'Erase $size';
  }
}
