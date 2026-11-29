// EN: Tests for the extra table period (TBL-11): inclusive bounds for each kind,
//     the cut at today, leap years, limits, and lenient storage round-trips.
// FR: Tests de la période supplémentaire du tableau (TBL-11) : bornes incluses
//     pour chaque sorte, coupure à aujourd'hui, années bissextiles, limites et
//     allers-retours tolérants avec le stockage.

import 'package:flutter_test/flutter_test.dart';
import 'package:snowbird_in_usa_tracker/logic/input_limits.dart';
import 'package:snowbird_in_usa_tracker/models/count_window.dart';

int _length(({DateTime start, DateTime end}) b) =>
    DateTime.utc(b.end.year, b.end.month, b.end.day)
        .difference(DateTime.utc(b.start.year, b.start.month, b.start.day))
        .inDays +
    1;

void main() {
  final today = DateTime(2026, 11, 29);

  group('lastDays', () {
    test('180 days end today and include today', () {
      final b = CountWindow.lastDays(180).bounds(today);
      expect(b.end, today);
      expect(b.start, DateTime(2026, 6, 3));
      expect(_length(b), 180);
    });

    test('one day is today only', () {
      final b = CountWindow.lastDays(1).bounds(today);
      expect(b.start, today);
      expect(b.end, today);
    });

    test('a time of day on today is ignored', () {
      final b = CountWindow.lastDays(7).bounds(DateTime(2026, 11, 29, 23, 59));
      expect(b.end, today);
      expect(_length(b), 7);
    });

    test('a span across a daylight-saving change still has N days', () {
      // EN: 1 November 2026 is the US and Canadian fall-back date; calendar
      //     arithmetic must not lose or gain a day.
      // FR: Le 1er novembre 2026 est le passage à l'heure normale aux
      //     États-Unis et au Canada ; le calcul de calendrier ne doit ni perdre
      //     ni gagner un jour.
      final b = CountWindow.lastDays(30).bounds(DateTime(2026, 11, 15));
      expect(b.start, DateTime(2026, 10, 17));
      expect(_length(b), 30);
    });

    test('limits are enforced', () {
      expect(
        () => CountWindow.lastDays(InputLimits.minWindowDays - 1),
        throwsRangeError,
      );
      expect(
        () => CountWindow.lastDays(InputLimits.maxWindowDays + 1),
        throwsRangeError,
      );
      expect(
        CountWindow.lastDays(InputLimits.maxWindowDays).days,
        InputLimits.maxWindowDays,
      );
    });
  });

  group('twelveMonthsTo', () {
    test('to 31 March 2026 is 1 April 2025 to 31 March 2026', () {
      final b = CountWindow.twelveMonthsTo(DateTime(2026, 3, 31)).bounds(today);
      expect(b.start, DateTime(2025, 4, 1));
      expect(b.end, DateTime(2026, 3, 31));
      expect(_length(b), 365);
    });

    test('a span containing 29 February has 366 days', () {
      final b = CountWindow.twelveMonthsTo(DateTime(2028, 3, 31))
          .bounds(DateTime(2028, 4, 1));
      expect(b.start, DateTime(2027, 4, 1));
      expect(_length(b), 366);
    });

    test('to 29 February 2028 starts on 1 March 2027', () {
      final b = CountWindow.twelveMonthsTo(DateTime(2028, 2, 29))
          .bounds(DateTime(2028, 3, 1));
      expect(b.start, DateTime(2027, 3, 1));
      expect(b.end, DateTime(2028, 2, 29));
      expect(_length(b), 366);
    });

    test('to 31 December is the calendar year', () {
      final b =
          CountWindow.twelveMonthsTo(DateTime(2025, 12, 31)).bounds(today);
      expect(b.start, DateTime(2025, 1, 1));
      expect(b.end, DateTime(2025, 12, 31));
    });

    test('an end after today is cut at today', () {
      final b = CountWindow.twelveMonthsTo(DateTime(2027, 3, 31)).bounds(today);
      expect(b.start, DateTime(2026, 4, 1));
      expect(b.end, today);
    });
  });

  group('range', () {
    test('both ends are included', () {
      final b = CountWindow.range(DateTime(2026, 1, 10), DateTime(2026, 1, 20))
          .bounds(today);
      expect(_length(b), 11);
    });

    test('a single day is allowed', () {
      final d = DateTime(2026, 5, 5);
      final b = CountWindow.range(d, d).bounds(today);
      expect(b.start, d);
      expect(b.end, d);
    });

    test('an end before the start is refused', () {
      expect(
        () => CountWindow.range(DateTime(2026, 2, 2), DateTime(2026, 2, 1)),
        throwsArgumentError,
      );
    });

    test('an end after today is cut at today', () {
      final b = CountWindow.range(DateTime(2026, 11, 1), DateTime(2027, 1, 1))
          .bounds(today);
      expect(b.end, today);
    });

    test('a range entirely after today comes back empty, start after end', () {
      final b = CountWindow.range(DateTime(2027, 1, 1), DateTime(2027, 2, 1))
          .bounds(today);
      expect(b.start.isAfter(b.end), isTrue);
    });
  });

  group('storage', () {
    test('every kind round-trips', () {
      for (final w in [
        CountWindow.lastDays(183),
        CountWindow.twelveMonthsTo(DateTime(2026, 3, 31)),
        CountWindow.range(DateTime(2025, 12, 1), DateTime(2026, 4, 15)),
      ]) {
        expect(CountWindow.fromJson(w.toJson()), w);
      }
    });

    test('unknown, damaged or out-of-limit values give null, never throw', () {
      for (final bad in <Object?>[
        null,
        'lastDays',
        <String, dynamic>{},
        {'kind': 'fortnightly'},
        {'kind': 'lastDays'},
        {'kind': 'lastDays', 'days': 0},
        {'kind': 'lastDays', 'days': InputLimits.maxWindowDays + 1},
        {'kind': 'lastDays', 'days': '180'},
        {'kind': 'twelveMonthsTo', 'end': 'soon'},
        {'kind': 'twelveMonthsTo', 'end': '1200-01-01'},
        {'kind': 'range', 'start': '2026-02-02', 'end': '2026-02-01'},
        {'kind': 'range', 'end': '2026-02-01'},
      ]) {
        expect(CountWindow.fromJson(bad), isNull, reason: '$bad');
      }
    });
  });
}
