import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../logic.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String formatSize(int bytes) =>
      formatBytes(bytes, french: l10n.localeName == 'fr');

  /// "March 2024" or "Mars 2024".
  String monthLabel(int year, int month) {
    final label = DateFormat.yMMMM(
      l10n.localeName,
    ).format(DateTime(year, month));
    return label[0].toUpperCase() + label.substring(1);
  }

  String shortDate(DateTime date) =>
      DateFormat.yMd(l10n.localeName).format(date);
}
