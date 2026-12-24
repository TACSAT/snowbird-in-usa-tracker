// EN: Every screen, at large text on a small phone, in both languages, must lay out
//     without overflow and stay usable (NFR-5): the primary user is an older adult.
//     Also pins inline errors, clearable times and the permission order.
// FR: Chaque écran, en grand texte sur un petit téléphone, dans les deux langues,
//     doit se mettre en page sans débordement et rester utilisable (NFR-5) :
//     l'utilisateur principal est une personne âgée. Verrouille aussi les erreurs en
//     ligne, les heures effaçables et l'ordre de la permission.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snowbird_in_usa_tracker/screens/export_screen.dart';
import 'package:snowbird_in_usa_tracker/models/work_plan.dart';
import 'package:snowbird_in_usa_tracker/screens/work_calendar_screen.dart';
import 'package:snowbird_in_usa_tracker/logic/presence_ledger.dart';
import 'package:snowbird_in_usa_tracker/models/home_base.dart';
import 'package:snowbird_in_usa_tracker/screens/places_settings_screen.dart';
import 'package:snowbird_in_usa_tracker/state/presence_settings.dart';
import 'package:snowbird_in_usa_tracker/models/count_window.dart';
import 'package:snowbird_in_usa_tracker/models/place.dart';
import 'package:snowbird_in_usa_tracker/screens/place_picker_screen.dart';
import 'package:snowbird_in_usa_tracker/screens/split_stay_screen.dart';
import 'package:snowbird_in_usa_tracker/screens/visits_screen.dart';
import 'package:snowbird_in_usa_tracker/app.dart';
import 'package:snowbird_in_usa_tracker/config/app_identity.dart';
import 'package:snowbird_in_usa_tracker/l10n/app_localizations.dart';
import 'package:snowbird_in_usa_tracker/services/device_auth.dart';
import 'package:snowbird_in_usa_tracker/models/crossing_info.dart';
import 'package:snowbird_in_usa_tracker/models/day_alert.dart';
import 'package:snowbird_in_usa_tracker/models/trip.dart';
import 'package:snowbird_in_usa_tracker/screens/about_screen.dart';
import 'package:snowbird_in_usa_tracker/screens/alerts_screen.dart';
import 'package:snowbird_in_usa_tracker/screens/explore_screen.dart';
import 'package:snowbird_in_usa_tracker/screens/labeled_field.dart';
import 'package:snowbird_in_usa_tracker/screens/reference_screen.dart';
import 'package:snowbird_in_usa_tracker/screens/settings_screen.dart';
import 'package:snowbird_in_usa_tracker/screens/trip_edit_screen.dart';
import 'package:snowbird_in_usa_tracker/screens/trip_list_screen.dart';
import 'package:snowbird_in_usa_tracker/screens/value_row.dart';
import 'package:snowbird_in_usa_tracker/services/alert_scheduler.dart';
import 'package:snowbird_in_usa_tracker/services/storage_service.dart';
import 'package:snowbird_in_usa_tracker/state/alert_repository.dart';
import 'package:snowbird_in_usa_tracker/state/settings_controller.dart';
import 'package:snowbird_in_usa_tracker/state/trip_repository.dart';

class _Scheduler implements AlertScheduler {
  _Scheduler({this.granted = true});
  final bool granted;
  final log = <String>[];
  @override
  Future<bool> ensurePermissions() async {
    log.add('permission');
    return granted;
  }

  @override
  Future<void> reschedule(List<ScheduledAlert> schedule) async =>
      log.add('schedule');
}

// EN: A phone check that always refuses, so the lock screen stays up with its
//     longest text (the title plus the "not unlocked" line) for the layout check.
// FR: Une vérification du téléphone qui refuse toujours, pour que l'écran de
//     verrouillage reste affiché avec son texte le plus long (le titre et la ligne
//     « non déverrouillé ») pendant la vérification de mise en page.
class _RefusingAuth extends DeviceAuth {
  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<bool> check(String reason) async => false;
}

class _App {
  late final TripRepository trips;
  late final AlertRepository alerts;
  late final _Scheduler scheduler;
  late final PresenceSettings places;
}

Future<_App> _start(
  WidgetTester tester, {
  Size size = const Size(320, 568),
  double os = 1,
  double app = 1,
  String locale = 'en',
  bool highContrast = false,
  bool granted = true,
  bool lock = false,
  DeviceAuth? auth,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = os;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  SharedPreferences.setMockInitialValues({
    'snowbird.flags.disclaimerAck.v1': true,
    'snowbird.flags.backupReminderShown.v1': true,
    'snowbird.settings.textScale.v1': app,
    'snowbird.settings.locale.v1': locale,
    'snowbird.settings.highContrast.v1': highContrast,
    'snowbird.settings.appLock.v1': lock,
  });
  PackageInfo.setMockInitialValues(
    appName: 'SnowBird',
    packageName: 'x',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  final storage = StorageService(await SharedPreferences.getInstance());
  final result = _App()..scheduler = _Scheduler(granted: granted);
  result.trips = TripRepository(storage);
  result.places = PresenceSettings(storage);
  result.alerts = AlertRepository(
    storage,
    result.trips,
    scheduler: result.scheduler,
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        ChangeNotifierProvider.value(value: SettingsController(storage)),
        ChangeNotifierProvider.value(value: result.trips),
        ChangeNotifierProvider.value(value: result.places),
        ChangeNotifierProvider.value(value: result.alerts),
        Provider<AlertScheduler>.value(value: result.scheduler),
      ],
      child: auth == null ? const SnowBirdApp() : SnowBirdApp(deviceAuth: auth),
    ),
  );
  await tester.pumpAndSettle();
  return result;
}

Future<void> _open(WidgetTester tester, Widget screen) async {
  tester
      .state<NavigatorState>(find.byType(Navigator).first)
      .push(MaterialPageRoute<void>(builder: (_) => screen))
      .ignore();
  await tester.pumpAndSettle();
}

// EN: Text cut off by "..." on the current screen. App bar titles are exempt: one line
//     by platform convention, and they repeat what the user just tapped.
// FR: Textes coupés par « … » à l'écran. Les titres de barre sont exemptés : une ligne
//     par convention, et ils répètent ce que l'utilisateur vient de toucher.
List<String> _truncated(WidgetTester tester) {
  final found = <String>[];
  void visit(RenderObject node, bool inBar) {
    if (node is RenderParagraph && !inBar && node.didExceedMaxLines) {
      found.add(node.text.toPlainText());
    }
    node.visitChildren((c) => visit(c, inBar));
  }

  for (final e in find.byType(Scrollable).evaluate()) {
    visit(e.renderObject!, false);
  }
  return found;
}

// EN: Words that change with the language: the date dialog's own button, and a place name.
// FR: Des mots qui changent avec la langue : le bouton du dialogue de date et un nom de
//     lieu.
Finder _dialogOk(WidgetTester tester) => find.text(
      MaterialLocalizations.of(tester.element(find.byType(Dialog)))
          .okButtonLabel,
    );
String _yukonIn(String locale, {bool withCountry = false}) {
  final s = lookupAppLocalizations(Locale(locale));
  final name = s.placeName('CA_YT');
  return withCountry ? s.placeInCountry(name, s.placeName('CA')) : name;
}

void main() {
  final today = DateTime.now();
  final openTrip = Trip.create(
    arrivalDate: DateTime(today.year, today.month, today.day - 2),
    departureDate: null,
    status: TripStatus.actual,
    name: 'Winter in Hallandale Beach',
    arrivalInfo: const CrossingInfo(timeMinutes: 870),
  );

  // EN: The text sizes every layout test runs at: phone text scale (os), the app's
  //     own text scale (app), and high contrast on or off.
  // FR: Les tailles de texte de chaque test de mise en page : l'échelle du
  //     téléphone (os), celle de l'appli (app), et le contraste élevé ou non.
  const sizes = [
    (1.0, 1.0, false),
    (1.5, 1.6, false),
    (2.0, 1.6, false),
    (3.1, 1.0, false),
    (1.0, 1.0, true),
    (2.0, 1.6, true),
    (3.1, 1.0, true),
  ];

  for (final locale in ['en', 'fr', 'es']) {
    for (final (os, app, high) in sizes) {
      testWidgets('all screens fit: $locale os=$os app=$app high=$high',
          (tester) async {
        final a = await _start(
          tester,
          os: os,
          app: app,
          locale: locale,
          highContrast: high,
        );
        await a.trips.addTrip(openTrip);
        await a.trips.addTrip(
          Trip.create(
            arrivalDate: DateTime(2025, 1, 1),
            departureDate: DateTime(2025, 12, 31),
            status: TripStatus.planned,
          ),
        );
        final alert = DayAlert.create(
          thresholdDays: 120,
          windowDays: 365,
          hour: 9,
          minute: 0,
          label: 'Provincial coverage',
        );
        await a.alerts.addAlert(alert);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'list');

        for (final screen in [
          const TripEditScreen(),
          TripEditScreen(existing: openTrip),
          const ExploreScreen(),
          const AlertsScreen(),
          const AlertEditScreen(),
          AlertEditScreen(existing: alert),
          const SettingsScreen(),
          const ReferenceScreen(),
          const AboutScreen(),
          PlacePickerScreen(recent: [Place.parse('CA-ON'), Place.mexico]),
          SplitStayScreen(stay: openTrip),
          const VisitsScreen(),
          const VisitEditScreen(),
          const PlacesSettingsScreen(),
          const ExportScreen(),
          WorkCalendarScreen(
            from: DateTime(2026, 3, 2),
            to: DateTime(2026, 4, 15),
            plan: WorkPlan(weekdays: const {1, 2, 3, 4, 5}),
          ),
        ]) {
          await _open(tester, screen);
          final sections = find.byType(ExpansionTile);
          for (var i = sections.evaluate().length - 1; i >= 0; i--) {
            await tester.ensureVisible(sections.at(i));
            await tester.pumpAndSettle();
            await tester.tap(
              find
                  .descendant(
                    of: sections.at(i),
                    matching: find.byType(ListTile),
                  )
                  .first,
            );
            await tester.pumpAndSettle();
          }
          expect(
            _truncated(tester),
            isEmpty,
            reason: '${screen.runtimeType} cuts text off',
          );
          expect(
            tester.takeException(),
            isNull,
            reason: '${screen.runtimeType}',
          );
          // EN: Walk the whole screen so lazily-built parts are laid out too.
          // FR: Parcourir tout l'écran pour que les parties construites à la
          //     demande soient aussi mises en page.
          for (var i = 0; i < 12; i++) {
            await tester.drag(
              find.byType(Scrollable).hitTestable().first,
              const Offset(0, -300),
              warnIfMissed: false,
            );
            await tester.pump();
          }
          expect(
            tester.takeException(),
            isNull,
            reason: '${screen.runtimeType} scrolled',
          );
        }
      });

      testWidgets('trips are reachable: $locale os=$os app=$app high=$high',
          (tester) async {
        final a = await _start(
          tester,
          os: os,
          app: app,
          locale: locale,
          highContrast: high,
        );
        await a.trips.addTrip(openTrip);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Winter in Hallandale Beach'),
          100,
        );
        await tester.ensureVisible(find.text('Winter in Hallandale Beach'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Winter in Hallandale Beach'));
        await tester.pumpAndSettle();
        expect(find.byType(TripEditScreen), findsOneWidget);
      });
    }
  }

  // EN: The list grouped by journey (STY-11), and its rename dialog, at every
  //     text size in both languages: headings wrap, nothing is cut off.
  // FR: La liste groupée par voyage (STY-11), et sa boîte de renommage, à
  //     chaque taille de texte dans les deux langues : les en-têtes passent à
  //     la ligne, rien n'est coupé.
  for (final locale in ['en', 'fr', 'es']) {
    for (final (os, app, high) in sizes) {
      testWidgets('journeys fit: $locale os=$os app=$app high=$high',
          (tester) async {
        final strings = lookupAppLocalizations(Locale(locale));
        final a = await _start(
          tester,
          os: os,
          app: app,
          locale: locale,
          highContrast: high,
        );
        const journey = 'Winter along the Gulf coast, 2026 to 2027';
        await a.trips.addTrip(openTrip.copyWith(journey: journey));
        await a.trips.addTrip(
          Trip.create(
            arrivalDate: DateTime(today.year - 1, 1, 5),
            departureDate: DateTime(today.year - 1, 2, 5),
            status: TripStatus.actual,
            place: Place.parse('CA-NL'),
          ),
        );
        await a.places.setListByJourney(true);
        await tester.pumpAndSettle();
        final list = find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text(strings.journeyNone),
          300,
          scrollable: list,
        );
        await tester.pumpAndSettle();
        expect(_truncated(tester), isEmpty);
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.text(journey),
          -300,
          scrollable: list,
        );
        await tester.pumpAndSettle();
        expect(_truncated(tester), isEmpty);
        final rename = find.byTooltip('${strings.journeyRename}: $journey');
        await tester.ensureVisible(rename);
        await tester.pumpAndSettle();
        await tester.tap(rename);
        await tester.pumpAndSettle();
        expect(find.text(strings.journeyRenameHelper), findsOneWidget);
        expect(_truncated(tester), isEmpty);
        expect(tester.takeException(), isNull);
      });
    }
  }

  // EN: The other-period chooser and its days dialog (TBL-11) at every text
  //     size in both languages: every choice reachable, nothing cut off.
  // FR: Le choix d'une autre période et sa boîte de jours (TBL-11) à chaque
  //     taille de texte dans les deux langues : chaque choix atteignable, rien
  //     de coupé.
  for (final locale in ['en', 'fr', 'es']) {
    for (final (os, app, high) in sizes) {
      testWidgets('period dialogs fit: $locale os=$os app=$app high=$high',
          (tester) async {
        final strings = lookupAppLocalizations(Locale(locale));
        final a = await _start(
          tester,
          os: os,
          app: app,
          locale: locale,
          highContrast: high,
        );
        await a.places.setAutomatic(false, initial: [Place.canada]);
        await _open(tester, const PlacesSettingsScreen());
        final row = find.widgetWithText(ListTile, strings.placesWindowLabel);
        await tester.scrollUntilVisible(
          row,
          200,
          scrollable: find.byType(Scrollable).hitTestable().first,
        );
        await tester.pumpAndSettle();
        await tester.tap(row);
        await tester.pumpAndSettle();
        expect(_truncated(tester), isEmpty, reason: 'kind chooser');
        final option = find.text(strings.placesWindowLastDaysOption);
        await tester.ensureVisible(option);
        await tester.pumpAndSettle();
        await tester.tap(option);
        await tester.pumpAndSettle();
        expect(find.text(strings.placesWindowDaysField), findsOneWidget);
        expect(_truncated(tester), isEmpty, reason: 'days dialog');
        expect(tester.takeException(), isNull);
      });
    }
  }

  // EN: Two parts that are not pushed screens, so the loop above misses them: the
  //     "I have moved..." dialog (STY-3) and the lock screen (WRK-11). Both must fit
  //     at every text size, in both languages, with nothing cut off (section 18).
  // FR: Deux parties qui ne sont pas des écrans empilés, que la boucle ci-dessus
  //     manque donc : la boîte « J'ai changé de lieu... » (STY-3) et l'écran de
  //     verrouillage (WRK-11). Les deux doivent tenir à chaque taille de texte,
  //     dans les deux langues, sans rien de coupé (section 18).
  for (final locale in ['en', 'fr', 'es']) {
    for (final (os, app, high) in sizes) {
      testWidgets(
          'move dialog and lock screen fit: $locale os=$os app=$app '
          'high=$high', (tester) async {
        final strings = lookupAppLocalizations(Locale(locale));
        final a = await _start(
          tester,
          os: os,
          app: app,
          locale: locale,
          highContrast: high,
        );
        // EN: An earlier stay in Yukon, so the move offers it as a recent place.
        // FR: Un séjour antérieur au Yukon, pour que le changement le propose
        //     parmi les lieux récents.
        await a.trips.addTrip(
          Trip.create(
            arrivalDate: DateTime(today.year, today.month, today.day - 40),
            departureDate: DateTime(today.year, today.month, today.day - 20),
            status: TripStatus.actual,
            place: Place.parse('CA-YT'),
          ),
        );
        await a.trips.addTrip(openTrip);
        await tester.pumpAndSettle();
        final move = find.text(strings.movedOn);
        await tester.scrollUntilVisible(move, 100);
        await tester.ensureVisible(move);
        await tester.pumpAndSettle();
        await tester.tap(move);
        await tester.pumpAndSettle();
        final yukon = find.text(_yukonIn(locale, withCountry: true)).first;
        await tester.ensureVisible(yukon);
        await tester.pumpAndSettle();
        await tester.tap(yukon);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(
          _truncated(tester),
          isEmpty,
          reason: 'move dialog cuts text off',
        );
        expect(tester.takeException(), isNull, reason: 'move dialog');

        // EN: Unmount the first app, so the second starts fresh and locked
        //     instead of reusing the unlocked state.
        // FR: Démonter la première appli, pour que la seconde démarre à neuf et
        //     verrouillée au lieu de reprendre l'état déverrouillé.
        await tester.pumpWidget(const SizedBox());
        await _start(
          tester,
          os: os,
          app: app,
          locale: locale,
          highContrast: high,
          lock: true,
          auth: _RefusingAuth(),
        );
        expect(find.text(strings.lockTitle(AppIdentity.name)), findsOneWidget);
        expect(find.text(strings.lockFailed), findsOneWidget);
        expect(
          _truncated(tester),
          isEmpty,
          reason: 'lock screen cuts text off',
        );
        expect(tester.takeException(), isNull, reason: 'lock screen');
      });
    }
  }

  // EN: The Days present table at its fullest (regions open, a home row, an
  //     end-of-day place, the SPT, the notes) must fit on a small phone at the
  //     largest text, in both languages, with nothing cut off (ACC-1, TBL-10).
  // FR: Le tableau des jours de présence au plus complet (régions ouvertes, une
  //     ligne de domicile, un lieu en fin de journée, le critère de présence
  //     substantielle, les notes) doit tenir sur un petit téléphone au plus
  //     grand texte, dans les deux langues, sans rien de coupé (ACC-1, TBL-10).
  for (final locale in ['en', 'fr', 'es']) {
    for (final high in [false, true]) {
      testWidgets('the full table fits: $locale high=$high', (tester) async {
        final a = await _start(
          tester,
          os: 3.1,
          app: 1.6,
          locale: locale,
          highContrast: high,
        );
        final now = DateTime.now();
        DateTime ago(int n) => DateTime(now.year, now.month, now.day - n);
        for (final (place, from, to) in [
          ('US-FL', 120, 90),
          ('CA-NL', 90, 60),
          ('CA', 60, 50),
          ('CA-YT', 50, null),
        ]) {
          await a.trips.addTrip(
            Trip.create(
              arrivalDate: ago(from),
              departureDate: to == null ? null : ago(to),
              status: TripStatus.actual,
              place: Place.parse(place),
            ),
          );
        }
        await a.places.addHomePeriod(
          HomePeriod(place: Place.parse('CA-NL'), from: DateTime(2020)),
        );
        await a.places.setAutomatic(
          false,
          initial: [Place.canada, Place.unitedStates, Place.mexico],
        );
        await a.places.updateTracked(
          a.places.tracked![1]
              .copyWith(convention: CountingConvention.endOfDay),
        );
        // EN: Extra periods (TBL-11): the longest label (two dates) on Canada,
        //     inherited by its regions and "region not recorded", and 12 months
        //     to a date on the United States.
        // FR: Périodes supplémentaires (TBL-11) : le libellé le plus long (deux
        //     dates) sur le Canada, hérité par ses régions et « région non
        //     précisée », et 12 mois jusqu'à une date sur les États-Unis.
        await a.places.updateTracked(
          a.places.tracked![0].copyWith(
            window: CountWindow.range(ago(200), ago(1)),
          ),
        );
        await a.places.updateTracked(
          a.places.tracked![1].copyWith(
            window: CountWindow.twelveMonthsTo(ago(30)),
          ),
        );
        await a.places.setExpanded(Place.canada, true);
        // EN: Days worked on, with a worked stay: every row gains a line.
        // FR: Jours travaillés activés, avec un séjour travaillé : chaque
        //     ligne gagne une ligne.
        await a.places.setWorkEnabled(true);
        final yukon = a.trips.trips.firstWhere(
          (t) => t.place == Place.parse('CA-YT'),
        );
        await a.trips.updateTrip(
          yukon.copyWith(work: WorkPlan(weekdays: const {1, 2, 3, 4, 5})),
        );
        await tester.pumpAndSettle();
        expect(find.text(_yukonIn(locale)), findsOneWidget);
        // EN: Both periods really are drawn: the range on Canada, its regions
        //     and "region not recorded" (several), 12 months on the US (its
        //     presence line and, with work on, its worked line).
        // FR: Les deux périodes sont bien dessinées : la plage sur le Canada,
        //     ses régions et « région non précisée » (plusieurs), 12 mois sur
        //     les États-Unis (sa ligne de présence et, avec le travail activé,
        //     sa ligne de jours travaillés).
        expect(
          find.textContaining(
            {
              'en': '12 months to ',
              'fr': '12 mois ',
              'es': '12 meses ',
            }[locale]!,
          ),
          findsNWidgets(2),
        );
        expect(
          find.textContaining(
            {'en': ' to ', 'fr': 'Du ', 'es': 'Del '}[locale]!,
          ),
          findsAtLeastNWidgets(3),
        );
        expect(_truncated(tester), isEmpty);
        expect(tester.takeException(), isNull);
        for (var i = 0; i < 12; i++) {
          await tester.drag(
            find.byType(Scrollable).hitTestable().first,
            const Offset(0, -300),
            warnIfMissed: false,
          );
          await tester.pump();
        }
        expect(_truncated(tester), isEmpty);
        expect(tester.takeException(), isNull);
        // EN: The places screen with both periods chosen, at the same size.
        // FR: L'écran des lieux avec les deux périodes choisies, à la même
        //     taille.
        await _open(tester, const PlacesSettingsScreen());
        for (var i = 0; i < 12; i++) {
          await tester.drag(
            find.byType(Scrollable).hitTestable().first,
            const Offset(0, -300),
            warnIfMissed: false,
          );
          await tester.pump();
          expect(_truncated(tester), isEmpty);
        }
        expect(tester.takeException(), isNull);
        // EN: The stay screen with its days worked section, at the same size.
        // FR: L'écran du séjour avec sa section des jours travaillés, à la
        //     même taille.
        await _open(
          tester,
          TripEditScreen(
            existing: a.trips.trips.firstWhere(
              (t) => t.place == Place.parse('CA-YT'),
            ),
          ),
        );
        await tester.ensureVisible(
          find.text(
            lookupAppLocalizations(Locale(locale)).workCorrectDays,
          ),
        );
        await tester.pumpAndSettle();
        expect(_truncated(tester), isEmpty);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final (os, app, expected) in [
    (1.0, 1.0, 1.0),
    (1.0, 1.6, 1.6),
    (1.5, 1.6, 2.0),
    (3.0, 1.6, 3.0),
    (2.0, 0.85, 1.7),
  ]) {
    testWidgets('text scale os=$os app=$app gives $expected', (tester) async {
      await _start(tester, os: os, app: app);
      final context = tester.element(find.byType(TripListScreen));
      expect(MediaQuery.textScalerOf(context).scale(10), expected * 10);
    });
  }

  testWidgets('date errors are inline, visible, and clear on correction',
      (tester) async {
    await _start(tester);
    await _open(tester, const TripEditScreen());
    final save = find.widgetWithText(FilledButton, 'Save');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Select an arrival date.').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Arrival date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Select an arrival date.'), findsNothing);

    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(
      find.text('Select a departure date.').hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('an optional crossing time can be cleared', (tester) async {
    final a = await _start(tester, size: const Size(800, 1600));
    await a.trips.addTrip(openTrip);
    await _open(tester, TripEditScreen(existing: openTrip));
    await tester.tap(find.text('Entry crossing (optional)'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear time'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Clear time'), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(a.trips.trips.single.arrivalInfo, isNull);
  });

  Future<void> fillAlert(WidgetTester tester) async {
    await tester.enterText(
      find.widgetWithText(LabeledField, 'Notify me at this many days'),
      '30',
    );
    await tester.enterText(
      find.widgetWithText(LabeledField, 'Counted within the last (days)'),
      '365',
    );
    await tester.tap(find.text('Delivery time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  testWidgets('permission is asked before the first schedule', (tester) async {
    final a = await _start(tester, size: const Size(800, 1600));
    await _open(tester, const AlertEditScreen());
    await fillAlert(tester);
    a.scheduler.log.clear();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(a.scheduler.log, ['permission', 'schedule']);
    expect(a.alerts.alertCount, 1);
  });

  testWidgets('a refused permission keeps the alert and says so',
      (tester) async {
    final a = await _start(
      tester,
      size: const Size(800, 1600),
      granted: false,
    );
    await _open(tester, const AlertEditScreen());
    await fillAlert(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(a.alerts.alertCount, 1);
    expect(find.textContaining('Notifications are turned off'), findsOneWidget);
  });

  testWidgets('an inactive alert asks for nothing until it is switched on',
      (tester) async {
    final a = await _start(tester, size: const Size(800, 1600));
    await _open(tester, const AlertsScreen());
    await _open(tester, const AlertEditScreen());
    await fillAlert(tester);
    await tester.tap(find.text('Active'));
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(a.scheduler.log, isNot(contains('permission')));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(a.scheduler.log.indexOf('permission'), greaterThanOrEqualTo(0));
    expect(a.alerts.alerts.single.enabled, isTrue);
  });

  testWidgets('a missing delivery time and an off-screen field are caught',
      (tester) async {
    final a = await _start(tester);
    await _open(tester, const AlertEditScreen());
    final save = find.widgetWithText(FilledButton, 'Save');
    await tester.scrollUntilVisible(
      save,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(a.alerts.alertCount, 0);
    expect(find.text('Choose a delivery time.'), findsOneWidget);
  });

  testWidgets('a missing delivery time alone blocks saving', (tester) async {
    final a = await _start(tester, size: const Size(800, 1600));
    await _open(tester, const AlertEditScreen());
    for (final (field, value) in [
      ('Notify me at this many days', '30'),
      ('Counted within the last (days)', '365'),
    ]) {
      await tester.enterText(find.widgetWithText(LabeledField, field), value);
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Choose a delivery time.'), findsOneWidget);
    expect(a.alerts.alertCount, 0);
  });

  for (final locale in ['en', 'fr', 'es']) {
    testWidgets('filled what-if fits at the largest text: $locale',
        (tester) async {
      final a = await _start(tester, os: 3.1, locale: locale);
      await a.trips.addTrip(openTrip);
      await _open(tester, const ExploreScreen());
      final list = find.byType(Scrollable).last;
      final strings = lookupAppLocalizations(Locale(locale));
      for (final label in [strings.whatIfArrival, strings.whatIfDeparture]) {
        await tester.scrollUntilVisible(
          find.text(label),
          200,
          scrollable: list,
        );
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(_dialogOk(tester));
        await tester.pumpAndSettle();
      }
      final save = find.byType(FilledButton);
      await tester.scrollUntilVisible(save, 200, scrollable: list);
      expect(tester.takeException(), isNull);
      expect(save, findsOneWidget);
    });
  }

  for (final locale in ['en', 'fr', 'es']) {
    for (final os in [1.0, 2.0, 3.1]) {
      testWidgets('date and time dialogs fit: $locale os=$os', (tester) async {
        final a = await _start(tester, os: os, locale: locale);
        await a.trips.addTrip(openTrip);
        for (final (screen, index) in <(Widget, int)>[
          (TripEditScreen(existing: openTrip), 1),
          (const AlertEditScreen(), 1),
        ]) {
          await _open(tester, screen);
          final row = find.byType(ValueRow).at(index);
          await tester.ensureVisible(row);
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(of: row, matching: find.byType(ListTile)),
          );
          await tester.pumpAndSettle();
          expect(find.byType(Dialog), findsOneWidget);
          expect(
            tester.takeException(),
            isNull,
            reason: '${screen.runtimeType}',
          );
          await tester.tap(_dialogOk(tester));
          await tester.pumpAndSettle();
        }
      });
    }
  }

  testWidgets('every field keeps its label for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await _start(tester, size: const Size(800, 1600));
    await _open(tester, const AlertEditScreen());
    final fields = find.byType(LabeledField);
    expect(fields, findsNWidgets(5));
    for (var i = 0; i < 5; i++) {
      final widget = tester.widget<LabeledField>(fields.at(i));
      final node = tester.getSemantics(
        find.descendant(of: fields.at(i), matching: find.byType(EditableText)),
      );
      expect(node.getSemanticsData().flagsCollection.isTextField, isTrue);
      expect(node.label, contains(widget.label));
    }
    handle.dispose();
  });

  testWidgets('a trip from decades ago can be opened and its date picked',
      (tester) async {
    final a = await _start(tester, size: const Size(800, 1600));
    for (final year in [1940, 1995]) {
      final old = Trip.create(
        arrivalDate: DateTime(year, 1, 5),
        departureDate: DateTime(year, 1, 9),
        status: TripStatus.actual,
      );
      await a.trips.addTrip(old);
      await _open(tester, TripEditScreen(existing: old));
      await tester.tap(find.text('Arrival date'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('January 5, $year'), findsOneWidget);
    }
  });

  testWidgets('the arrival picker reaches well past ten years back',
      (tester) async {
    await _start(tester, size: const Size(800, 1600));
    await _open(tester, const TripEditScreen());
    await tester.tap(find.text('Arrival date'));
    await tester.pumpAndSettle();
    final dialog = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(dialog.firstDate.year, lessThanOrEqualTo(1970));
  });

  for (final locale in ['en', 'fr', 'es']) {
    testWidgets(
        'the export sheet fits and scrolls at the largest text: $locale',
        (tester) async {
      final a = await _start(tester, os: 3.1, locale: locale);
      await a.trips.addTrip(openTrip);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.ios_share_rounded));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_truncated(tester), isEmpty);
      // EN: The screen is a lazy list: scroll to the last format, checking
      //     the text on the way, so every part is laid out at this size.
      // FR: L'écran est une liste paresseuse : défiler jusqu'au dernier
      //     format en vérifiant le texte en chemin, afin que chaque partie
      //     soit mise en page à cette taille.
      final last = find.byIcon(Icons.print_outlined);
      await tester.scrollUntilVisible(
        last,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(_truncated(tester), isEmpty);
      expect(last.hitTestable(), findsOneWidget);
    });
  }
}
