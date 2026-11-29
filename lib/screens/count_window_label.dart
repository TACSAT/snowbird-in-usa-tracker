// EN: The words for an extra table period (TBL-11), shared by the table card
//     and the places settings so both always describe a period the same way.
//     Dates use the short local format, like the stay list.
// FR: Les mots d'une période supplémentaire du tableau (TBL-11), partagés par
//     la carte du tableau et les réglages des lieux afin que les deux décrivent
//     toujours une période de la même façon. Les dates suivent le format court
//     local, comme la liste des séjours.

import 'package:intl/intl.dart';

import 'package:snowbird_in_usa_tracker/l10n/app_localizations.dart';
import 'package:snowbird_in_usa_tracker/models/count_window.dart';

String countWindowLabel(AppLocalizations strings, CountWindow window) {
  final dateFmt = DateFormat.yMMMd(strings.localeName);
  return switch (window.kind) {
    CountWindowKind.lastDays => strings.windowLastDays(window.days),
    CountWindowKind.twelveMonthsTo =>
      strings.windowTwelveMonthsTo(dateFmt.format(window.end!)),
    CountWindowKind.range => strings.windowRange(
        dateFmt.format(window.start!),
        dateFmt.format(window.end!),
      ),
  };
}
