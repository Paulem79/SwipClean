// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get trash => 'Corbeille';

  @override
  String alreadySorted(String title) {
    return '$title est déjà trié ✨';
  }

  @override
  String get sortAgainQuestion => 'Tu veux le repasser en revue ?';

  @override
  String get no => 'Non';

  @override
  String get sortAgain => 'Retrier';

  @override
  String pendingReview(int count) {
    return '$count à jeter — vérifier';
  }

  @override
  String get toDelete => 'À jeter';

  @override
  String get needAccess =>
      'SwipClean a besoin d’accéder à tes photos et vidéos.\nTout reste sur ton téléphone.';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get noPhotos => 'Aucune photo trouvée.';

  @override
  String get refresh => 'Actualiser';

  @override
  String get limitedTitle => 'Accès limité à certaines photos';

  @override
  String get limitedSubtitle => 'Touche ici pour tout autoriser';

  @override
  String get onThisDay => 'Ce jour-là';

  @override
  String get recents => 'Récentes';

  @override
  String fileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return '$_temp0';
  }

  @override
  String sortedProgress(int done, int total) {
    return '$done / $total triés';
  }

  @override
  String thrownSoFar(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers jetés',
      one: '1 fichier jeté',
    );
    return '🎉 $_temp0 · $size depuis le début';
  }

  @override
  String get undo => 'Annuler';

  @override
  String get share => 'Partager';

  @override
  String get delete => 'Jeter';

  @override
  String get keep => 'Garder';

  @override
  String get stampKeep => 'ON GARDE';

  @override
  String get stampDelete => 'À JETER';

  @override
  String videoLabel(String duration) {
    return 'Vidéo · $duration';
  }

  @override
  String get previewUnavailable => 'Aperçu indisponible';

  @override
  String get playbackFailed => 'Lecture impossible';

  @override
  String get nothingToDelete => '🏆\nTout est gardé, rien à jeter !';

  @override
  String get lastLook =>
      'Un dernier coup d’œil : touche une photo pour la sauver.';

  @override
  String get backHome => 'Retour à l’accueil';

  @override
  String get oneMoment => 'Un instant…';

  @override
  String deleteSelection(int count, String size) {
    return 'Jeter $count · $size';
  }

  @override
  String failed(String error) {
    return 'Une erreur est survenue : $error';
  }

  @override
  String get wellDone => 'Bravo !';

  @override
  String get trashInfo =>
      'Ils restent dans la corbeille d’Android pendant 30 jours.\nVide-la pour libérer l’espace tout de suite.';

  @override
  String sinceStart(String files, String size) {
    return 'Depuis le début : $files, $size';
  }

  @override
  String get seeTrash => 'Voir la corbeille';

  @override
  String get trashEmpty => '🧹\nCorbeille vide';

  @override
  String get trashHint => 'Touche des éléments pour n’en choisir que certains';

  @override
  String selectedCount(int count) {
    return '$count sélectionné(s)';
  }

  @override
  String get restoreAll => 'Tout restaurer';

  @override
  String get restore => 'Restaurer';

  @override
  String erase(String size) {
    return 'Effacer $size';
  }
}
