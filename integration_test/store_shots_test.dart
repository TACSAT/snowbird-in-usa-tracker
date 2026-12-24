// EN: Captures the store screenshots on a real platform, in English, French and
//     Spanish, with an invented but believable year of stays. The pictures are
//     taken by the host (tools/store_shots.py), because only the host sees the
//     status bar: this side prints "SHOT <name>" and then waits. It also builds
//     the presence record, the flagship, exactly as the export screen does.
//     Run it with tools/store_shots.py. It clears the app's data first.
// FR: Capture les images des magasins sur une vraie plateforme, en anglais, en
//     français et en espagnol, avec une année de séjours inventée mais
//     plausible. C'est l'hôte (tools/store_shots.py) qui prend les images, car
//     lui seul voit la barre d'état : ce côté-ci affiche « SHOT <nom> » puis
//     attend. Il construit aussi la fiche de présence, la fonction phare,
//     exactement comme l'écran d'export. À lancer avec tools/store_shots.py.
//     Il efface d'abord les données de l'appli.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:snowbird_in_usa_tracker/app.dart';
import 'package:snowbird_in_usa_tracker/l10n/app_localizations.dart';
import 'package:snowbird_in_usa_tracker/logic/presence_record.dart';
import 'package:snowbird_in_usa_tracker/models/day_visit.dart';
import 'package:snowbird_in_usa_tracker/models/home_base.dart';
import 'package:snowbird_in_usa_tracker/models/place.dart';
import 'package:snowbird_in_usa_tracker/models/trip.dart';
import 'package:snowbird_in_usa_tracker/screens/explore_screen.dart';
import 'package:snowbird_in_usa_tracker/screens/export_screen.dart';
import 'package:snowbird_in_usa_tracker/services/alert_scheduler.dart';
import 'package:snowbird_in_usa_tracker/services/record_exporter.dart';
import 'package:snowbird_in_usa_tracker/services/storage_service.dart';
import 'package:snowbird_in_usa_tracker/state/alert_repository.dart';
import 'package:snowbird_in_usa_tracker/state/presence_settings.dart';
import 'package:snowbird_in_usa_tracker/state/settings_controller.dart';
import 'package:snowbird_in_usa_tracker/state/trip_repository.dart';

// EN: No notifications: a permission prompt would cover the screen.
// FR: Aucune notification : une demande d'autorisation couvrirait l'écran.
class _NoScheduler implements AlertScheduler {
  @override
  Future<bool> ensurePermissions() async => true;

  @override
  Future<void> reschedule(List<ScheduledAlert> schedule) async {}
}

DateTime _ago(int n) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - n);
}

// EN: The names a traveller would type, in the traveller's own language.
// FR: Les noms qu'un voyageur écrirait, dans sa propre langue.
const _journeys = {
  'en': ['Winter in Florida', 'Summer by the sea', 'Texas and Mexico'],
  'fr': ['Hiver en Floride', 'Été au bord de la mer', 'Texas et Mexique'],
  'es': ['Invierno en Florida', 'Verano junto al mar', 'Texas y México'],
};

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('store shots', (tester) async {
    final files = <String, String>{};
    // EN: One iOS build serves both the iPhone and the iPad, so the device is
    //     recognised here, not at build time.
    // FR: Une seule version iOS sert à l'iPhone et à l'iPad ; l'appareil est
    //     donc reconnu ici, et non à la compilation.
    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    final device = !Platform.isIOS
        ? 'android'
        : size.shortestSide >= 600
            ? 'ipad'
            : 'iphone';
    final prefs = await SharedPreferences.getInstance();

    Future<void> shot(String language, String name) async {
      await tester.pumpAndSettle();
      // ignore: avoid_print
      print('SHOT $language-$name');
      await Future<void>.delayed(const Duration(seconds: 3));
    }

    for (final language in ['en', 'fr', 'es']) {
      await prefs.clear();
      await prefs.setBool('snowbird.flags.disclaimerAck.v1', true);
      await prefs.setBool('snowbird.flags.backupReminderShown.v1', true);
      final strings = lookupAppLocalizations(Locale(language));
      final storage = StorageService(prefs);
      final settings = SettingsController(storage);
      final trips = TripRepository(storage);
      final places = PresenceSettings(storage);
      final alerts = AlertRepository(storage, trips, scheduler: _NoScheduler());
      await settings.setLocale(Locale(language));

      // EN: A winter in Florida, a summer in Nova Scotia, a day in New York,
      //     Texas now and Mexico planned; home is Ontario.
      // FR: Un hiver en Floride, un été en Nouvelle-Écosse, une journée à New
      //     York, le Texas maintenant et le Mexique prévu ; domicile en Ontario.
      final names = _journeys[language]!;
      for (final (place, from, to, journey) in [
        ('US-FL', 411, 271, names[0]),
        ('CA-NS', 170, 120, names[1]),
        ('US-TX', 19, null, names[2]),
        ('MX-NAY', -22, -50, names[2]),
      ]) {
        await trips.addTrip(
          Trip.create(
            arrivalDate: _ago(from),
            departureDate: to == null ? null : _ago(to),
            status: from < 0 ? TripStatus.planned : TripStatus.actual,
            place: Place.parse(place),
            journey: journey,
          ),
        );
      }
      await trips.addVisit(
        DayVisit.create(date: _ago(90), place: Place.parse('US-NY')),
      );
      await places.addHomePeriod(
        HomePeriod(place: Place.parse('CA-ON'), from: DateTime(2020)),
      );
      await places.setExpanded(Place.unitedStates, true);

      await tester.pumpWidget(
        MultiProvider(
          key: ValueKey(language),
          providers: [
            Provider<StorageService>.value(value: storage),
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider.value(value: trips),
            ChangeNotifierProvider.value(value: places),
            ChangeNotifierProvider.value(value: alerts),
            Provider<AlertScheduler>.value(value: _NoScheduler()),
          ],
          child: const SnowBirdApp(),
        ),
      );
      await shot(language, '2-days');

      NavigatorState nav() =>
          tester.state<NavigatorState>(find.byType(Navigator).first);
      Future<void> open(Widget screen) async {
        nav().push(MaterialPageRoute<void>(builder: (_) => screen)).ignore();
        await tester.pumpAndSettle();
      }

      await open(const ExportScreen());
      await shot(language, '3-export');
      nav().pop();
      await tester.pumpAndSettle();

      // EN: A possible stay, entered through the real date pickers.
      // FR: Un séjour possible, saisi avec les vrais sélecteurs de date.
      await open(const ExploreScreen());
      for (final (label, months, day) in [
        (strings.whatIfArrival, 3, '5'),
        (strings.whatIfDeparture, 1, '2'),
      ]) {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        for (var i = 0; i < months; i++) {
          await tester.tap(find.byIcon(Icons.chevron_right));
          await tester.pumpAndSettle();
        }
        final dialog = find.byType(DatePickerDialog);
        await tester.tap(
          find.descendant(of: dialog, matching: find.text(day)),
        );
        await tester.tap(
          find.descendant(of: dialog, matching: find.byType(TextButton)).last,
        );
        await tester.pumpAndSettle();
      }
      await Scrollable.ensureVisible(
        tester.element(find.text(strings.whatIfHeading)),
        alignment: 0.02,
      );
      await shot(language, '4-plan');
      nav().pop();
      await tester.pumpAndSettle();

      await places.setListByJourney(true);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
      await shot(language, '5-journeys');

      // EN: The record itself, sharp enough for a large tablet.
      // FR: La fiche elle-même, assez nette pour une grande tablette.
      final record = PresenceRecord.build(
        trips: trips.trips,
        visits: trips.visits,
        scope: null,
        tracked: places.tracked,
        home: places.home,
      );
      final pdf = await RecordExporter.buildPdf(
        record,
        strings: strings,
        localeName: language,
      );
      final page = await Printing.raster(pdf, pages: [0], dpi: 220).first;
      files['store/$device/$language-1-record.png'] =
          base64Encode(await page.toPng());
    }
    binding.reportData = files;
    await prefs.clear();
  });
}
