// EN: Tests for the Days present table data (REQUIREMENTS-places.md section 9):
//     which rows appear, in what order, with which figures, and that every
//     figure equals the engine's.
// FR: Tests des données du tableau des jours de présence
//     (REQUIREMENTS-places.md, section 9) : quelles lignes apparaissent, dans
//     quel ordre, avec quels chiffres, et que chaque chiffre égale celui du
//     moteur.

import 'package:flutter_test/flutter_test.dart';
import 'package:snowbird_in_usa_tracker/logic/day_counter.dart';
import 'package:snowbird_in_usa_tracker/logic/presence_ledger.dart';
import 'package:snowbird_in_usa_tracker/logic/presence_table.dart';
import 'package:snowbird_in_usa_tracker/models/count_window.dart';
import 'package:snowbird_in_usa_tracker/models/day_visit.dart';
import 'package:snowbird_in_usa_tracker/models/home_base.dart';
import 'package:snowbird_in_usa_tracker/models/place.dart';
import 'package:snowbird_in_usa_tracker/models/tracked_place.dart';
import 'package:snowbird_in_usa_tracker/models/trip.dart';
import 'package:snowbird_in_usa_tracker/models/work_plan.dart';

final _today = DateTime(2026, 11, 26);
final _on = Place.parse('CA-ON');
final _qc = Place.parse('CA-QC');
final _fl = Place.parse('US-FL');

var _n = 0;
Trip _stay(
  Place place,
  DateTime a,
  DateTime? d, {
  TripStatus status = TripStatus.actual,
}) =>
    Trip(
      id: 's${_n++}',
      arrivalDate: a,
      departureDate: d,
      status: status,
      place: place,
    );

PresenceTable _table(
  List<Trip> stays, {
  List<TrackedPlace>? tracked,
  HomeBase? home,
  List<DayVisit> visits = const [],
}) =>
    PresenceTable.build(
      stays: stays,
      visits: visits,
      home: home,
      tracked: tracked,
      today: _today,
    );

void main() {
  test('a US-only user sees one row and the SPT, as simple as before', () {
    final stays = [
      _stay(Place.unitedStates, DateTime(2026, 1, 5), DateTime(2026, 3, 31)),
    ];
    final t = _table(stays);
    expect(t.entries, hasLength(1));
    final us = t.entries.single;
    expect(us.row.place, Place.unitedStates);
    expect(us.row.recorded.thisYear, 86);
    expect(us.expandable, isFalse, reason: 'no region to show');
    expect(us.regionNotRecorded.thisYear, 86);
    expect(
      t.spt?.totalSixths,
      DayCounter.substantialPresence(trips: stays, asOf: _today).totalSixths,
    );
    expect(t.hasCrossingDays, isFalse);
    expect(t.now, isNull);
    expect(t.conventions, {CountingConvention.anyPart});
  });

  test('automatic rows: countries in catalogue order, regions by days', () {
    final t = _table([
      _stay(_fl, DateTime(2026, 1, 5), DateTime(2026, 3, 31)),
      _stay(_on, DateTime(2026, 3, 31), DateTime(2026, 6, 1)),
      _stay(_qc, DateTime(2026, 6, 1), DateTime(2026, 6, 10)),
      _stay(Place.canada, DateTime(2026, 6, 10), DateTime(2026, 6, 20)),
      _stay(Place.mexico, DateTime(2026, 11, 1), null),
    ]);
    expect(
      t.entries.map((e) => e.row.place),
      [Place.canada, Place.unitedStates, Place.mexico],
    );
    final canada = t.entries.first;
    expect(canada.expandable, isTrue);
    expect(canada.regions.map((r) => r.place), [_on, _qc]);
    expect(canada.regionNotRecorded.thisYear, 11);
    expect(canada.row.recorded.thisYear, 82, reason: "31 March to 20 June");
    expect(t.hasCrossingDays, isTrue, reason: '31 March: Florida and Ontario');
    expect(t.now?.stay.place, Place.mexico);
    expect(t.now?.days, 26);
  });

  test('planned stays never appear in the table', () {
    final t = _table([
      _stay(
        Place.mexico,
        DateTime(2026, 1, 1),
        DateTime(2026, 1, 9),
        status: TripStatus.planned,
      ),
    ]);
    expect(t.entries, isEmpty);
    expect(t.spt, isNull);
  });

  test('a chosen list keeps its order, hides empty rows unless pinned', () {
    final stays = [_stay(_on, DateTime(2026, 2, 1), DateTime(2026, 2, 10))];
    final t = _table(
      stays,
      tracked: [
        const TrackedPlace(Place.mexico),
        const TrackedPlace(Place.unitedStates, pinned: true),
        TrackedPlace(_on),
      ],
    );
    expect(t.entries.map((e) => e.row.place), [Place.unitedStates, _on]);
    expect(t.entries.first.row.recorded.isZero, isTrue);
    expect(t.spt, isNotNull, reason: 'the US is tracked, even at zero');
    final ontario = t.entries.last;
    expect(ontario.regions, isEmpty, reason: 'a region tracked on its own');
    expect(ontario.row.recorded.thisYear, 10);
  });

  test('no SPT without the United States as an entry (TBL-7)', () {
    final t = _table(
      [_stay(_fl, DateTime(2026, 2, 1), DateTime(2026, 2, 10))],
      tracked: [TrackedPlace(_fl)],
    );
    expect(t.entries.single.row.place, _fl);
    expect(t.spt, isNull);
  });

  test('each place uses its own convention (CNT-1)', () {
    final stays = [
      _stay(_on, DateTime(2026, 1, 1), DateTime(2026, 1, 10)),
      _stay(Place.parse('US-NY'), DateTime(2026, 1, 10), DateTime(2026, 1, 15)),
      _stay(_qc, DateTime(2026, 1, 15), DateTime(2026, 1, 20)),
    ];
    final t = _table(
      stays,
      tracked: [
        const TrackedPlace(Place.canada),
        const TrackedPlace(
          Place.unitedStates,
          convention: CountingConvention.endOfDay,
        ),
      ],
    );
    expect(t.entries[0].row.recorded.thisYear, 16);
    expect(t.entries[1].row.recorded.thisYear, 5);
    expect(t.conventions, CountingConvention.values.toSet());
  });

  test('home base: assumed days apart, home country shown with none recorded',
      () {
    final home = HomeBase([HomePeriod(place: _on, from: DateTime(2020))]);
    final t = _table(
      [_stay(_fl, DateTime(2026, 1, 5), DateTime(2026, 3, 31))],
      home: home,
    );
    expect(
      t.entries.map((e) => e.row.place),
      [Place.canada, Place.unitedStates],
    );
    final canada = t.entries.first;
    expect(canada.row.recorded.isZero, isTrue);
    final year = _today.difference(DateTime(2026)).inDays + 1;
    expect(canada.row.assumed.thisYear, year - 86 + 2);
    expect(canada.regions.single.place, _on);
    expect(canada.regions.single.assumed.thisYear, canada.row.assumed.thisYear);
    expect(t.notRecorded.isZero, isTrue);
  });

  test('without home base, unrecorded days are their own row', () {
    final t = _table([_stay(_fl, DateTime(2026, 1, 5), DateTime(2026, 3, 31))]);
    expect(
      t.notRecorded.thisYear,
      _today.difference(DateTime(2026)).inDays + 1 - 86,
    );
  });

  test('day visits count, by any part of the day', () {
    final t = _table(
      [_stay(_on, DateTime(2026, 1, 1), null)],
      visits: [DayVisit(id: 'v', date: DateTime(2026, 4, 2), place: _fl)],
    );
    final us = t.entries.firstWhere((e) => e.row.place == Place.unitedStates);
    expect(us.row.recorded.thisYear, 1);
    expect(t.spt?.currentYearDays, 1);
  });

  test('figures equal the ledger for every entry and window', () {
    final stays = [
      _stay(_fl, DateTime(2025, 11, 1), DateTime(2026, 3, 31)),
      _stay(_on, DateTime(2026, 3, 31), DateTime(2026, 8, 1)),
      _stay(Place.mexico, DateTime(2026, 8, 1), null),
    ];
    final ledger = PresenceLedger.build(
      stays: stays,
      from: DateTime(2025, 11, 27),
      to: _today,
      today: _today,
    );
    for (final entry in _table(stays).entries) {
      final p = entry.row.place;
      expect(
        entry.row.recorded.thisYear,
        ledger.daysIn(p, start: DateTime(2026)),
      );
      expect(entry.row.recorded.last365, ledger.daysIn(p));
    }
  });

  // EN: TBL-11, other periods per row. Each extra figure must equal the
  //     engine's own count over the same dates, so the table can never say
  //     something the tested ledger does not.
  // FR: TBL-11, autres périodes par rangée. Chaque chiffre supplémentaire doit
  //     égaler le compte du moteur sur les mêmes dates, afin que le tableau ne
  //     puisse jamais dire autre chose que le registre testé.
  group('extra period per row (TBL-11)', () {
    PresenceLedger ledgerOver(List<Trip> stays, DateTime from) =>
        PresenceLedger.build(
          stays: stays,
          from: from,
          to: _today,
          today: _today,
          convention: CountingConvention.anyPart,
        );

    test('no period: extra is null and the row is unchanged', () {
      final stays = [_stay(_on, DateTime(2026, 6, 1), DateTime(2026, 6, 30))];
      final row = _table(stays, tracked: [const TrackedPlace(Place.canada)])
          .entries
          .single;
      expect(row.row.recorded.extra, isNull);
      expect(row.row.window, isNull);
      expect(row.row.recorded.thisYear, 30);
    });

    test('last 180 days equals the ledger over the same dates', () {
      final window = CountWindow.lastDays(180);
      final stays = [
        _stay(_on, DateTime(2026, 4, 1), DateTime(2026, 7, 15)),
        _stay(_fl, DateTime(2026, 7, 15), DateTime(2026, 9, 30)),
        _stay(_qc, DateTime(2026, 9, 30), null),
      ];
      final t = _table(
        stays,
        tracked: [TrackedPlace(Place.canada, window: window)],
      );
      final b = window.bounds(_today);
      final l = ledgerOver(stays, b.start);
      final canada = t.entries.single;
      expect(
        canada.row.recorded.extra,
        l.daysIn(Place.canada, start: b.start, end: b.end),
      );
      // EN: Worked out by hand: the period is 31 May to 26 November 2026.
      //     Ontario 31 May to 15 July is 46 days; Quebec 30 September to
      //     26 November is 58. 104 in Canada.
      // FR: Calculé à la main : la période va du 31 mai au 26 novembre 2026.
      //     Ontario du 31 mai au 15 juillet : 46 jours ; Québec du
      //     30 septembre au 26 novembre : 58. 104 au Canada.
      expect(b.start, DateTime(2026, 5, 31));
      expect(canada.row.recorded.extra, 104);
      expect(canada.row.window, window);
    });

    test('regions and "region not recorded" use their country period', () {
      final window = CountWindow.lastDays(30);
      final stays = [
        _stay(_on, DateTime(2026, 10, 1), DateTime(2026, 11, 10)),
        _stay(Place.canada, DateTime(2026, 11, 10), null),
      ];
      final canada = _table(
        stays,
        tracked: [TrackedPlace(Place.canada, window: window)],
      ).entries.single;
      // EN: 28 October to 26 November: Ontario 28 Oct to 10 Nov is 14 days;
      //     Canada with no region 10 to 26 Nov is 17; Canada 30.
      // FR: Du 28 octobre au 26 novembre : Ontario du 28 oct. au 10 nov. :
      //     14 jours ; Canada sans région du 10 au 26 nov. : 17 ; Canada 30.
      expect(canada.row.recorded.extra, 30);
      expect(canada.regions.single.place, _on);
      expect(canada.regions.single.recorded.extra, 14);
      expect(canada.regions.single.window, window);
      expect(canada.regionNotRecorded.extra, 17);
    });

    test('a period before the fixed windows counts days they do not show', () {
      // EN: 2023 is outside both "this year" and "last 365": the ledger must
      //     start earlier for this row, or it would silently count zero.
      // FR: 2023 est hors de « cette année » et des « 365 derniers jours » :
      //     le registre doit commencer plus tôt pour cette rangée, sinon il
      //     compterait zéro sans le dire.
      final window = CountWindow.range(DateTime(2023), DateTime(2023, 12, 31));
      final stays = [
        _stay(Place.mexico, DateTime(2023, 1, 10), DateTime(2023, 3, 10)),
      ];
      final t = _table(
        stays,
        tracked: [TrackedPlace(Place.mexico, window: window)],
      );
      final mx = t.entries.single.row;
      expect(mx.recorded.thisYear, 0);
      expect(mx.recorded.last365, 0);
      expect(mx.recorded.extra, 60, reason: '10 January to 10 March 2023');
      expect(mx.isEmpty, isFalse, reason: 'shown while its period has days');
    });

    test('an old crossing day in a widened ledger adds no crossing note', () {
      final window = CountWindow.range(DateTime(2023), DateTime(2023, 12, 31));
      final stays = [
        _stay(_on, DateTime(2023, 1, 1), DateTime(2023, 2, 1)),
        _stay(_fl, DateTime(2023, 2, 1), DateTime(2023, 3, 1)),
      ];
      final t = _table(
        stays,
        tracked: [TrackedPlace(Place.canada, window: window)],
      );
      expect(t.entries.single.row.recorded.extra, 32);
      expect(t.hasCrossingDays, isFalse);
    });

    test('12 months to a date, and a stored range after today, count right',
        () {
      final stays = [
        _stay(_on, DateTime(2025, 3, 25), DateTime(2025, 4, 5)),
      ];
      final t = _table(
        stays,
        tracked: [
          TrackedPlace(
            Place.canada,
            window: CountWindow.twelveMonthsTo(DateTime(2025, 3, 31)),
          ),
          TrackedPlace(
            _on,
            window: CountWindow.range(DateTime(2027), DateTime(2027, 2, 1)),
            pinned: true,
          ),
        ],
      );
      // EN: 1 April 2024 to 31 March 2025 holds 25 to 31 March: 7 days.
      // FR: Du 1er avril 2024 au 31 mars 2025 : du 25 au 31 mars, 7 jours.
      expect(t.entries.first.row.recorded.extra, 7);
      expect(t.entries.last.row.recorded.extra, 0);
    });

    test('days worked use the same period', () {
      final window = CountWindow.lastDays(10);
      final stays = [
        Trip(
          id: 'w',
          arrivalDate: DateTime(2026, 11, 1),
          departureDate: null,
          status: TripStatus.actual,
          place: _on,
          work: WorkPlan(weekdays: const {1, 2, 3, 4, 5}),
        ),
      ];
      final row = _table(
        stays,
        tracked: [TrackedPlace(_on, window: window)],
      ).entries.single.row;
      final b = window.bounds(_today);
      expect(
        row.worked.extra,
        ledgerOver(stays, b.start).workedIn(_on, start: b.start, end: b.end),
      );
      // EN: 17 to 26 November 2026: weekdays are 17-20 and 23-26, 8 days.
      // FR: Du 17 au 26 novembre 2026 : jours de semaine 17-20 et 23-26, 8.
      expect(row.worked.extra, 8);
    });
  });

  test('a tracked place with a period round-trips; old JSON still loads', () {
    final withWindow =
        TrackedPlace(_on, pinned: true, window: CountWindow.lastDays(183));
    final back = TrackedPlace.fromJson(withWindow.toJson());
    expect(back.window, withWindow.window);
    expect(back.pinned, isTrue);
    final old = TrackedPlace.fromJson(
      {'place': 'CA-ON', 'convention': 'anyPart', 'pinned': false},
    );
    expect(old.window, isNull);
    final damaged = TrackedPlace.fromJson({
      'place': 'CA-ON',
      'convention': 'anyPart',
      'pinned': false,
      'window': {'kind': 'nextYear'},
    });
    expect(damaged.window, isNull, reason: 'unknown period, row still loads');
    expect(withWindow.copyWith(window: null).window, isNull);
    expect(withWindow.copyWith(pinned: false).window, withWindow.window);
  });
}
