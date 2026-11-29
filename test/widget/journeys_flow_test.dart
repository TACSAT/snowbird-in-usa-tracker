// EN: Journeys on screen (STY-11): the editor suggests names already used, the
//     list can be shown by journey (and remembers it), headings give each
//     journey's span, and a journey can be renamed in one step.
// FR: Les voyages à l'écran (STY-11) : l'éditeur suggère les noms déjà
//     utilisés, la liste peut s'afficher par voyage (et s'en souvient), les
//     en-têtes donnent l'étendue de chaque voyage, et un voyage peut être
//     renommé en une étape.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:snowbird_in_usa_tracker/l10n/app_localizations.dart';
import 'package:snowbird_in_usa_tracker/models/place.dart';
import 'package:snowbird_in_usa_tracker/models/trip.dart';
import 'package:snowbird_in_usa_tracker/screens/trip_edit_screen.dart';
import 'package:snowbird_in_usa_tracker/screens/trip_list_screen.dart';
import 'package:snowbird_in_usa_tracker/services/storage_service.dart';
import 'package:snowbird_in_usa_tracker/state/presence_settings.dart';
import 'package:snowbird_in_usa_tracker/state/trip_repository.dart';

const _onboarded = {
  'snowbird.flags.disclaimerAck.v1': true,
  'snowbird.flags.backupReminderShown.v1': true,
  'snowbird.flags.placesNoteShown.v1': true,
};

class _App {
  late StorageService storage;
  late TripRepository trips;
  late PresenceSettings settings;
}

Widget _wrap(_App app, Widget home) => MultiProvider(
      providers: [
        Provider<StorageService>.value(value: app.storage),
        ChangeNotifierProvider<TripRepository>.value(value: app.trips),
        ChangeNotifierProvider<PresenceSettings>.value(value: app.settings),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

DateTime _daysAgo(int n) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - n);
}

Trip _stay(Place place, int from, int? to, {String? journey}) => Trip.create(
      arrivalDate: _daysAgo(from),
      departureDate: to == null ? null : _daysAgo(to),
      status: TripStatus.actual,
      place: place,
      journey: journey,
    );

Future<_App> _start(
  WidgetTester tester,
  List<Trip> stays, {
  Widget home = const TripListScreen(),
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(_onboarded);
  final app = _App()
    ..storage = StorageService(await SharedPreferences.getInstance());
  app
    ..trips = TripRepository(app.storage)
    ..settings = PresenceSettings(app.storage);
  for (final stay in stays) {
    await app.trips.addTrip(stay);
  }
  await tester.pumpWidget(_wrap(app, home));
  await tester.pumpAndSettle();
  return app;
}

void main() {
  testWidgets('no journey anywhere: no "by journey" choice', (tester) async {
    await _start(tester, [_stay(Place.parse('CA-ON'), 30, 10)]);
    expect(find.text('By journey'), findsNothing);
  });

  testWidgets('the editor suggests a journey already used', (tester) async {
    final app = await _start(tester, [
      _stay(Place.parse('US-FL'), 120, 60, journey: 'Winter 2027'),
      _stay(Place.parse('CA-ON'), 60, 30),
    ]);
    final ontario =
        app.trips.trips.firstWhere((t) => t.place == Place.parse('CA-ON'));
    await tester.pumpWidget(_wrap(app, TripEditScreen(existing: ontario)));
    await tester.pumpAndSettle();
    expect(find.text('Journey (optional)'), findsOneWidget);

    final field = find.descendant(
      of: find.byType(RawAutocomplete<String>),
      matching: find.byType(TextFormField),
    );
    await tester.ensureVisible(field);
    await tester.enterText(field, 'win');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Winter 2027'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Save'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      app.trips.trips.where((t) => t.journey == 'Winter 2027'),
      hasLength(2),
    );
  });

  testWidgets('by journey: headings, remembered, and renamed in one step',
      (tester) async {
    final handle = tester.ensureSemantics();
    final app = await _start(tester, [
      _stay(Place.parse('US-FL'), 200, 150, journey: 'Wnter'),
      _stay(Place.parse('US-AZ'), 150, 120, journey: 'Wnter'),
      _stay(Place.parse('CA-ON'), 120, 30),
      _stay(Place.parse('CA-YT'), 30, null, journey: 'Yukon work'),
    ]);
    expect(find.text('No journey'), findsNothing, reason: 'by date first');

    await tester.tap(find.text('By journey'));
    await tester.pumpAndSettle();
    expect(app.settings.listByJourney, isTrue);
    expect(find.text('Wnter'), findsOneWidget);
    expect(find.text('Yukon work'), findsOneWidget);
    expect(find.text('No journey'), findsOneWidget);
    // EN: Most recently started journey first; stays without one last.
    // FR: Le voyage commencé le plus récemment en premier ; les séjours sans
    //     voyage en dernier.
    final yukonY = tester.getTopLeft(find.text('Yukon work')).dy;
    final winterY = tester.getTopLeft(find.text('Wnter')).dy;
    final noneY = tester.getTopLeft(find.text('No journey')).dy;
    expect(yukonY < winterY && winterY < noneY, isTrue);
    expect(find.textContaining('2 stays, '), findsOneWidget);
    expect(find.textContaining('1 stay, '), findsNWidgets(2));
    expect(
      find.textContaining(RegExp(r'^1 stay, .+ – ongoing$')),
      findsOneWidget,
    );
    expect(
      tester
          .getSemantics(find.bySemanticsLabel(RegExp('^Wnter')))
          .flagsCollection
          .isHeader,
      isTrue,
    );

    // EN: Remembered across a restart.
    // FR: Mémorisé d'un lancement à l'autre.
    app.settings = PresenceSettings(app.storage);
    await tester.pumpWidget(_wrap(app, const TripListScreen()));
    await tester.pumpAndSettle();
    expect(find.text('No journey'), findsOneWidget);

    await tester.tap(find.byTooltip('Rename journey: Wnter'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Wnter'),
      'Winter 2026',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Winter 2026'), findsOneWidget);
    expect(find.text('Wnter'), findsNothing);
    expect(app.trips.journeys, ['Yukon work', 'Winter 2026']);
    handle.dispose();
  });
}
