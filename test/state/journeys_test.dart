// EN: Tests for journeys (STY-11): the stay's journey name in storage, the
//     list of names, renaming in one step, and that moving on and splitting
//     keep a stay's journey. A journey never changes a count.
// FR: Tests des voyages (STY-11) : le nom de voyage du séjour dans le
//     stockage, la liste des noms, le renommage en une étape, et le fait que
//     changer de lieu et diviser gardent le voyage d'un séjour. Un voyage ne
//     change jamais un compte.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snowbird_in_usa_tracker/logic/input_limits.dart';
import 'package:snowbird_in_usa_tracker/logic/presence_ledger.dart';
import 'package:snowbird_in_usa_tracker/models/place.dart';
import 'package:snowbird_in_usa_tracker/models/trip.dart';
import 'package:snowbird_in_usa_tracker/services/storage_service.dart';
import 'package:snowbird_in_usa_tracker/state/trip_repository.dart';

final _today = DateTime(2026, 11, 26);
final _on = Place.parse('CA-ON');
final _qc = Place.parse('CA-QC');
final _fl = Place.parse('US-FL');

// EN: Storage whose writes can be made to fail, as a full disk would.
// FR: Un stockage dont les écritures peuvent échouer, comme un disque plein.
class _Storage extends StorageService {
  _Storage(super.prefs);
  bool fail = false;

  @override
  Future<void> saveTrips(List<Trip> trips) async {
    if (fail) throw const StorageWriteException();
    return super.saveTrips(trips);
  }
}

Future<(TripRepository, _Storage)> _repo() async {
  SharedPreferences.setMockInitialValues({});
  final storage = _Storage(await SharedPreferences.getInstance());
  return (TripRepository(storage, now: () => _today), storage);
}

Trip _stay(
  Place place,
  DateTime from,
  DateTime? to, {
  String? journey,
}) =>
    Trip.create(
      arrivalDate: from,
      departureDate: to,
      status: TripStatus.actual,
      place: place,
      journey: journey,
    );

void main() {
  group('the journey name on a stay', () {
    test('is trimmed, capped, and empty means none', () {
      expect(
        _stay(_on, _today, _today, journey: '  Winter  ').journey,
        'Winter',
      );
      expect(_stay(_on, _today, _today, journey: '   ').journey, isNull);
      final long = 'x' * (InputLimits.maxJourneyNameLength + 20);
      expect(
        _stay(_on, _today, _today, journey: long).journey!.length,
        InputLimits.maxJourneyNameLength,
      );
    });

    test('round-trips; old stays without the key have none', () {
      final stay = _stay(_on, _today, _today, journey: 'Winter 2027');
      final back = Trip.fromJson(stay.toJson());
      expect(back.journey, 'Winter 2027');
      final none = _stay(_on, _today, _today);
      expect(none.toJson().containsKey('journey'), isFalse);
      expect(Trip.fromJson(none.toJson()).journey, isNull);
    });

    test('copyWith keeps, changes or clears it', () {
      final stay = _stay(_on, _today, _today, journey: 'A');
      expect(stay.copyWith(notes: 'n').journey, 'A');
      expect(stay.copyWith(journey: 'B').journey, 'B');
      expect(stay.copyWith(journey: null).journey, isNull);
      expect(stay.copyWith(journey: '  ').journey, isNull);
    });

    test('changes no count', () {
      PresenceLedger ledger(List<Trip> stays) => PresenceLedger.build(
            stays: stays,
            from: DateTime(2026),
            to: _today,
            today: _today,
            convention: CountingConvention.anyPart,
          );
      final plain = [
        _stay(_on, DateTime(2026, 1, 1), DateTime(2026, 2, 1)),
        _stay(_fl, DateTime(2026, 2, 1), DateTime(2026, 4, 1)),
      ];
      final named = [
        for (final t in plain) t.copyWith(journey: 'Winter 2026'),
      ];
      for (final place in [Place.canada, Place.unitedStates, _on, _fl]) {
        expect(ledger(named).daysIn(place), ledger(plain).daysIn(place));
      }
    });
  });

  group('the repository', () {
    test('lists names once, the most recently started first', () async {
      final (repo, _) = await _repo();
      await repo.addTrip(
        _stay(_on, DateTime(2025, 1, 1), DateTime(2025, 2, 1), journey: 'Old'),
      );
      await repo.addTrip(
        _stay(_fl, DateTime(2026, 1, 1), DateTime(2026, 2, 1), journey: 'New'),
      );
      await repo.addTrip(
        _stay(_on, DateTime(2025, 3, 1), DateTime(2025, 4, 1), journey: 'Old'),
      );
      await repo
          .addTrip(_stay(_qc, DateTime(2026, 5, 1), DateTime(2026, 6, 1)));
      expect(repo.journeys, ['New', 'Old']);
    });

    test('renames every stay of a journey, and only those', () async {
      final (repo, _) = await _repo();
      await repo.addTrip(
        _stay(
          _on,
          DateTime(2026, 1, 1),
          DateTime(2026, 2, 1),
          journey: 'Wnter',
        ),
      );
      await repo.addTrip(
        _stay(
          _fl,
          DateTime(2026, 2, 1),
          DateTime(2026, 4, 1),
          journey: 'Wnter',
        ),
      );
      await repo.addTrip(
        _stay(
          _qc,
          DateTime(2026, 5, 1),
          DateTime(2026, 6, 1),
          journey: 'Spring',
        ),
      );
      await repo.renameJourney('Wnter', ' Winter ');
      expect(repo.journeys, ['Spring', 'Winter']);
      expect(
        repo.trips.where((t) => t.journey == 'Winter').length,
        2,
      );
      expect(repo.trips.where((t) => t.journey == 'Spring').length, 1);
    });

    test('renaming onto a used name joins them; empty takes stays out',
        () async {
      final (repo, _) = await _repo();
      await repo.addTrip(
        _stay(_on, DateTime(2026, 1, 1), DateTime(2026, 2, 1), journey: 'A'),
      );
      await repo.addTrip(
        _stay(_fl, DateTime(2026, 2, 1), DateTime(2026, 4, 1), journey: 'B'),
      );
      await repo.renameJourney('A', 'B');
      expect(repo.journeys, ['B']);
      await repo.renameJourney('B', '');
      expect(repo.journeys, isEmpty);
      expect(repo.trips.every((t) => t.journey == null), isTrue);
    });

    test('a failed rename changes nothing, in memory or on disk', () async {
      final (repo, storage) = await _repo();
      await repo.addTrip(
        _stay(_on, DateTime(2026, 1, 1), DateTime(2026, 2, 1), journey: 'A'),
      );
      await repo.addTrip(
        _stay(_fl, DateTime(2026, 2, 1), DateTime(2026, 4, 1), journey: 'A'),
      );
      storage.fail = true;
      await expectLater(
        repo.renameJourney('A', 'B'),
        throwsA(isA<StorageWriteException>()),
      );
      expect(repo.journeys, ['A']);
      storage.fail = false;
      final reloaded = TripRepository(storage, now: () => _today);
      expect(reloaded.journeys, ['A']);
    });

    test('an unknown journey is a no-op', () async {
      final (repo, storage) = await _repo();
      await repo.addTrip(_stay(_on, DateTime(2026, 1, 1), null, journey: 'A'));
      storage.fail = true;
      await repo.renameJourney('Z', 'B');
      expect(repo.journeys, ['A']);
    });

    test('moving on keeps the journey', () async {
      final (repo, _) = await _repo();
      await repo.addTrip(
        _stay(_on, DateTime(2026, 11, 1), null, journey: 'Winter 2027'),
      );
      final current = repo.trips.single;
      final next = await repo.moveOn(current, DateTime(2026, 11, 20), _fl);
      expect(next.journey, 'Winter 2027');
      expect(repo.trips.every((t) => t.journey == 'Winter 2027'), isTrue);
    });

    test('splitting keeps the journey on both parts', () async {
      final (repo, _) = await _repo();
      await repo.addTrip(
        _stay(
          Place.canada,
          DateTime(2026, 6, 1),
          DateTime(2026, 6, 30),
          journey: 'Summer',
        ),
      );
      await repo.splitStay(
        repo.trips.single,
        DateTime(2026, 6, 15),
        before: _on,
        after: _qc,
      );
      expect(repo.trips, hasLength(2));
      expect(repo.trips.every((t) => t.journey == 'Summer'), isTrue);
    });
  });
}
