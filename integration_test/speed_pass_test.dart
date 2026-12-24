// EN: Times the app with 2,000 stays (today's limit) and 10,000 stays (the
//     limit FEA-6 would allow) on the device it runs on. Decision 8 raises the
//     limit only if an OLD PHONE copes, so a simulator's times prove nothing
//     about that; run it on the phone itself, in profile mode, with
//     tools/speed_pass.sh. Times are reported, not judged by the test: only a
//     crash or a wrong result fails it. It clears the app's data first.
// FR: Chronomètre l'appli avec 2 000 séjours (la limite actuelle) et 10 000
//     séjours (la limite que permettrait FEA-6) sur l'appareil où il tourne. La
//     décision 8 ne relève la limite que si un VIEUX TÉLÉPHONE suit ; les temps
//     d'un simulateur ne prouvent donc rien à ce sujet. À lancer sur le
//     téléphone même, en mode profile, avec tools/speed_pass.sh. Le test
//     rapporte les temps sans les juger : seul un plantage ou un résultat faux
//     le fait échouer. Il efface d'abord les données de l'appli.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' show FrameTiming;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:snowbird_in_usa_tracker/app.dart';
import 'package:snowbird_in_usa_tracker/l10n/app_localizations.dart';
import 'package:snowbird_in_usa_tracker/logic/presence_record.dart';
import 'package:snowbird_in_usa_tracker/logic/presence_table.dart';
import 'package:snowbird_in_usa_tracker/models/place.dart';
import 'package:snowbird_in_usa_tracker/models/trip.dart';
import 'package:snowbird_in_usa_tracker/services/alert_scheduler.dart';
import 'package:snowbird_in_usa_tracker/services/device_auth.dart';
import 'package:snowbird_in_usa_tracker/services/record_exporter.dart';
import 'package:snowbird_in_usa_tracker/services/record_text.dart';
import 'package:snowbird_in_usa_tracker/services/storage_service.dart';
import 'package:snowbird_in_usa_tracker/state/alert_repository.dart';
import 'package:snowbird_in_usa_tracker/state/presence_settings.dart';
import 'package:snowbird_in_usa_tracker/state/settings_controller.dart';
import 'package:snowbird_in_usa_tracker/state/trip_repository.dart';

class _NoScheduler implements AlertScheduler {
  @override
  Future<bool> ensurePermissions() async => true;

  @override
  Future<void> reschedule(List<ScheduledAlert> schedule) async {}
}

class _NoAuth extends DeviceAuth {
  const _NoAuth();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<bool> check(String reason) async => false;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final report = <String, Object>{};

  for (final count in [2000, 10000]) {
    testWidgets('$count stays', timeout: const Timeout(Duration(minutes: 5)),
        (tester) async {
      final times = <String, int>{};
      Future<T> timed<T>(String name, Future<T> Function() work) async {
        final watch = Stopwatch()..start();
        final result = await work();
        times[name] = watch.elapsedMilliseconds;
        debugPrint('SPEED $count $name ${times[name]} ms');
        return result;
      }

      // EN: One stay a day, back to back, ending yesterday: the densest honest
      //     history, so 10,000 stays reach about 27 years back.
      // FR: Un séjour par jour, sans trou, jusqu'à hier : l'historique honnête
      //     le plus dense ; 10 000 séjours remontent donc à environ 27 ans.
      final codes = ['CA-ON', 'US-FL', 'MX-SON', 'CA-YT', 'US-AZ'];
      final now = DateTime.now();
      final stays = [
        for (var i = count; i >= 1; i--)
          Trip.create(
            arrivalDate: DateTime(now.year, now.month, now.day - i - 1),
            departureDate: DateTime(now.year, now.month, now.day - i),
            status: TripStatus.actual,
            place: Place.parse(codes[i % codes.length]),
          ),
      ];
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await prefs.setBool('snowbird.flags.disclaimerAck.v1', true);
      await prefs.setBool('snowbird.flags.backupReminderShown.v1', true);
      final storage = StorageService(prefs);
      await timed('save', () => storage.saveTrips(stays));
      final trips = await timed('load', () async => TripRepository(storage));
      expect(trips.tripCount, count);

      final table = await timed(
        'table',
        () async => PresenceTable.build(stays: trips.trips, today: now),
      );
      expect(table, isNotNull);

      // EN: The real app on screen, then ten long flings.
      // FR: La vraie appli à l'écran, puis dix longs défilements.
      final settings = SettingsController(storage);
      await settings.setLocale(const Locale('en'));
      await timed('first screen', () async {
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<StorageService>.value(value: storage),
              ChangeNotifierProvider.value(value: settings),
              ChangeNotifierProvider.value(value: trips),
              ChangeNotifierProvider(create: (_) => PresenceSettings(storage)),
              ChangeNotifierProvider(
                create: (_) =>
                    AlertRepository(storage, trips, scheduler: _NoScheduler()),
              ),
              Provider<AlertScheduler>.value(value: _NoScheduler()),
            ],
            child: const SnowBirdApp(deviceAuth: _NoAuth()),
          ),
        );
        await tester.pumpAndSettle();
      });
      // EN: A fling lasts as long as its animation, so its total time says
      //     nothing. What a person feels is a late frame: report the slowest
      //     one, and how many took longer than 1/60 of a second.
      // FR: Un défilement dure autant que son animation ; son temps total ne
      //     dit donc rien. Ce qu'on ressent, c'est une image en retard :
      //     rapporter la plus lente, et combien ont dépassé 1/60 de seconde.
      final frames = <int>[];
      void collect(List<FrameTiming> timings) =>
          frames.addAll(timings.map((t) => t.totalSpan.inMilliseconds));
      binding.addTimingsCallback(collect);
      for (var i = 0; i < 10; i++) {
        await tester.fling(
          find.byType(Scrollable).first,
          const Offset(0, -500),
          4000,
        );
        await tester.pumpAndSettle();
      }
      // EN: Frame times arrive in batches, up to a second late.
      // FR: Les temps d'image arrivent par lots, jusqu'à une seconde plus tard.
      await Future<void>.delayed(const Duration(seconds: 2));
      binding.removeTimingsCallback(collect);
      times['frames while scrolling'] = frames.length;
      times['late frames'] = frames.where((ms) => ms > 16).length;
      times['slowest frame'] = frames.fold(0, (a, b) => a > b ? a : b);

      final strings = lookupAppLocalizations(const Locale('en'));
      final record = await timed(
        'record',
        () async => PresenceRecord.build(trips: trips.trips, scope: null),
      );
      expect(await timed('csv', () async => record.toCsv()), isNotEmpty);
      expect(
        await timed('day-by-day csv', () async => record.toLedgerCsv()),
        isNotEmpty,
      );
      await timed(
        'text',
        () async => buildRecordText(record, strings: strings, localeName: 'en'),
      );
      final pdf = await timed(
        'pdf',
        () => RecordExporter.buildPdf(
          record,
          strings: strings,
          localeName: 'en',
        ),
      );
      expect(pdf, isNotEmpty);
      report['$count'] = times;
      await tester.pumpWidget(const SizedBox());
      await prefs.clear();
      final os = Platform.isIOS ? 'ios' : 'android';
      binding.reportData = {
        'speed_$os.json': base64Encode(utf8.encode(jsonEncode(report))),
      };
    });
  }
}
