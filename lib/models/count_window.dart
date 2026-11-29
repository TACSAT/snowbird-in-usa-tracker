// EN: An extra counting period for one row of the Days present table (TBL-11),
//     beside the two fixed ones (this calendar year, last 365 days). Three kinds:
//     - lastDays: the last N days, ending today (180 is only a suggestion; the
//       app sets no limit of its own and attaches no meaning to the number).
//     - twelveMonthsTo: the 12 months that end on a date the user picks, for
//       example the end of a tax year or the date on a permit.
//     - range: any two dates the user picks.
//     A period never ends after today: the table is the record of what has
//     happened, and planning belongs to Explore (what-if, ranges). A stored end
//     that has since become "after today" (clock change) is cut at today.
//     All dates are calendar-only DateTimes, like the rest of the model.
// FR: Une période de comptage supplémentaire pour une rangée du tableau des
//     jours de présence (TBL-11), à côté des deux périodes fixes (cette année
//     civile, 365 derniers jours). Trois sortes :
//     - lastDays : les N derniers jours, jusqu'à aujourd'hui (180 n'est qu'une
//       suggestion ; l'appli ne fixe aucune limite et ne donne aucun sens au
//       nombre).
//     - twelveMonthsTo : les 12 mois qui se terminent à une date choisie, par
//       exemple la fin d'une année fiscale ou la date d'un permis.
//     - range : deux dates quelconques choisies par l'utilisateur.
//     Une période ne se termine jamais après aujourd'hui : le tableau est
//     l'historique de ce qui a eu lieu, et la planification relève d'Explorer
//     (hypothèse, plages). Une fin enregistrée devenue « après aujourd'hui »
//     (changement d'horloge) est coupée à aujourd'hui. Toutes les dates sont des
//     DateTime sans heure, comme dans le reste du modèle.

import 'package:snowbird_in_usa_tracker/logic/input_limits.dart';

enum CountWindowKind { lastDays, twelveMonthsTo, range }

class CountWindow {
  final CountWindowKind kind;

  // EN: Only for lastDays: how many days, within InputLimits' window range.
  // FR: Seulement pour lastDays : combien de jours, dans la plage de fenêtre
  //     d'InputLimits.
  final int days;

  // EN: The chosen end date (twelveMonthsTo, range) and start date (range);
  //     null for the kinds that do not use them.
  // FR: La date de fin choisie (twelveMonthsTo, range) et la date de début
  //     (range) ; null pour les sortes qui ne s'en servent pas.
  final DateTime? start;
  final DateTime? end;

  // EN: The suggested number of days when the user first picks "last N days".
  // FR: Le nombre de jours suggéré quand l'utilisateur choisit d'abord « N
  //     derniers jours ».
  static const suggestedDays = 180;

  const CountWindow._(this.kind, {this.days = 0, this.start, this.end});

  // EN: Constructors validate their input the same way as alerts do: a value
  //     outside the limits is a programming error (the UI caps it first), and
  //     fromJson drops it instead of throwing.
  // FR: Les constructeurs valident leur entrée comme le font les alertes : une
  //     valeur hors limites est une erreur de programmation (l'interface la
  //     plafonne d'abord), et fromJson l'écarte au lieu de lever une exception.
  factory CountWindow.lastDays(int days) {
    if (days < InputLimits.minWindowDays || days > InputLimits.maxWindowDays) {
      throw RangeError.range(
        days,
        InputLimits.minWindowDays,
        InputLimits.maxWindowDays,
        'days',
      );
    }
    return CountWindow._(CountWindowKind.lastDays, days: days);
  }

  factory CountWindow.twelveMonthsTo(DateTime end) =>
      CountWindow._(CountWindowKind.twelveMonthsTo, end: _dateOnly(end));

  factory CountWindow.range(DateTime start, DateTime end) {
    final s = _dateOnly(start);
    final e = _dateOnly(end);
    if (e.isBefore(s)) {
      throw ArgumentError.value(end, 'end', 'is before start');
    }
    return CountWindow._(CountWindowKind.range, start: s, end: e);
  }

  // EN: The first and last date counted, both inclusive, as of [today]. The end
  //     is cut at today. The result can be "empty" (start after end) only for a
  //     period that lies entirely after today; callers then count zero.
  //     twelveMonthsTo: the start is the day after the same date one year
  //     earlier, so 12 months to 31 March 2026 is 1 April 2025 to 31 March 2026
  //     (365 or 366 days). "The same date one year earlier" is clamped to the
  //     end of its month: for 29 February 2028 it is 28 February 2027, and the
  //     period starts on 1 March 2027. (Letting DateTime overflow 30 February
  //     would start it on 2 March and lose a day.)
  // FR: La première et la dernière date comptées, toutes deux incluses, au
  //     [today] donné. La fin est coupée à aujourd'hui. Le résultat ne peut être
  //     « vide » (début après fin) que pour une période entièrement après
  //     aujourd'hui ; l'appelant compte alors zéro. twelveMonthsTo : le début
  //     est le lendemain de la même date un an plus tôt ; 12 mois jusqu'au
  //     31 mars 2026 vont donc du 1er avril 2025 au 31 mars 2026 (365 ou
  //     366 jours). « La même date un an plus tôt » est ramenée à la fin de son
  //     mois : pour le 29 février 2028, c'est le 28 février 2027, et la période
  //     commence le 1er mars 2027. (Laisser DateTime déborder au 30 février la
  //     ferait commencer le 2 mars et perdre un jour.)
  ({DateTime start, DateTime end}) bounds(DateTime today) {
    final day = _dateOnly(today);
    DateTime cut(DateTime d) => d.isAfter(day) ? day : d;
    switch (kind) {
      case CountWindowKind.lastDays:
        return (
          start: DateTime(day.year, day.month, day.day - (days - 1)),
          end: day,
        );
      case CountWindowKind.twelveMonthsTo:
        final e = end!;
        final lastOfMonth = DateTime(e.year - 1, e.month + 1, 0).day;
        final yearBefore = DateTime(
          e.year - 1,
          e.month,
          e.day > lastOfMonth ? lastOfMonth : e.day,
        );
        return (
          start: DateTime(
            yearBefore.year,
            yearBefore.month,
            yearBefore.day + 1,
          ),
          end: cut(e),
        );
      case CountWindowKind.range:
        return (start: start!, end: cut(end!));
    }
  }

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        if (kind == CountWindowKind.lastDays) 'days': days,
        if (start != null) 'start': _iso(start!),
        if (end != null) 'end': _iso(end!),
      };

  // EN: Lenient on purpose: an unknown kind (from a newer version) or a value
  //     outside the limits gives null, so the row simply shows no extra period
  //     instead of the whole tracked-place list failing to load.
  // FR: Tolérant à dessein : une sorte inconnue (d'une version plus récente) ou
  //     une valeur hors limites donne null ; la rangée n'affiche alors aucune
  //     période supplémentaire, au lieu que toute la liste des lieux suivis ne
  //     se charge pas.
  static CountWindow? fromJson(Object? json) {
    if (json is! Map) return null;
    final kind =
        CountWindowKind.values.where((k) => k.name == json['kind']).firstOrNull;
    DateTime? date(String key) {
      final raw = json[key];
      if (raw is! String) return null;
      final parsed = DateTime.tryParse(raw);
      if (parsed == null || parsed.year < InputLimits.minTripYear) return null;
      return _dateOnly(parsed);
    }

    try {
      switch (kind) {
        case CountWindowKind.lastDays:
          final days = json['days'];
          return days is int ? CountWindow.lastDays(days) : null;
        case CountWindowKind.twelveMonthsTo:
          final e = date('end');
          return e == null ? null : CountWindow.twelveMonthsTo(e);
        case CountWindowKind.range:
          final s = date('start');
          final e = date('end');
          return s == null || e == null ? null : CountWindow.range(s, e);
        case null:
          return null;
      }
    } on ArgumentError {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is CountWindow &&
      other.kind == kind &&
      other.days == days &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(kind, days, start, end);

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String _iso(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
