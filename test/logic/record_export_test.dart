// EN: Headless verification of the PDF builder (FR-8). buildPdf is pure Dart
//     (the pdf package), so it runs without a device — which lets us prove the
//     risky part: that real French + typographic input yields a well-formed PDF
//     with the bundled font. The PNG raster, print dialog and share sheet need
//     platform channels, so their real behaviour is verified on a device.
//
// FR: Vérification hors-appareil du constructeur de PDF (FR-8). buildPdf est du Dart
//     pur (le paquet pdf), donc il s'exécute sans appareil — ce qui permet de
//     prouver la partie risquée : qu'une vraie entrée française + typographique
//     donne un PDF bien formé avec la police intégrée. Le rendu PNG, la boîte
//     d'impression et la feuille de partage exigent des canaux de plateforme ; leur
//     comportement réel se vérifie sur un appareil.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart' show Locale, Rect;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

import 'package:snowbird_in_usa_tracker/l10n/app_localizations.dart';
import 'package:snowbird_in_usa_tracker/logic/presence_record.dart';
import 'package:snowbird_in_usa_tracker/models/crossing_info.dart';
import 'package:snowbird_in_usa_tracker/models/trip.dart';
import 'package:snowbird_in_usa_tracker/services/record_exporter.dart';
import 'package:snowbird_in_usa_tracker/services/record_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // EN: In a running app, flutter_localizations initialises intl's date symbols
  //     for the active locale; a bare test must do it itself, or DateFormat throws.
  // FR: Dans une appli en cours, flutter_localizations initialise les symboles de
  //     date d'intl pour la locale active ; un test nu doit le faire lui-même, sinon
  //     DateFormat lève une exception.
  // EN: One fake share platform for the whole file, registered before any test:
  //     SharePlus.instance binds to the first platform it sees and keeps it, so a
  //     fake set later inside a test would never be called. Tests reset it.
  // FR: Un seul faux de partage pour tout le fichier, inscrit avant tout test :
  //     SharePlus.instance se lie à la première plateforme vue et la garde, donc
  //     un faux posé plus tard dans un test ne serait jamais appelé. Les tests le
  //     réinitialisent.
  final fake = _FakeShare();
  SharePlatform.instance = fake;
  setUp(() {
    fake
      ..params = null
      ..existedDuringShare = null
      ..fail = false;
  });

  setUpAll(() async {
    await initializeDateFormatting();
  });

  // EN: A trip whose text deliberately contains characters outside Latin-1 or that
  //     need normalising: accents, guillemets, an em dash.
  // FR: Un séjour dont le texte contient volontairement des caractères hors Latin-1
  //     ou à normaliser : accents, guillemets, un tiret cadratin.
  final trips = [
    Trip(
      id: 'a',
      arrivalDate: DateTime(2025, 1, 3),
      departureDate: DateTime(2025, 3, 10),
      status: TripStatus.actual,
      name: 'Hiver à Hallandale — golf & soleil',
      notes: 'Passage « terrestre » à Lacolle',
    ),
  ];

  bool looksLikePdf(List<int> bytes) =>
      bytes.length > 1000 && String.fromCharCodes(bytes.take(5)) == '%PDF-';

  test('buildPdf emits a valid PDF for the French locale without choking',
      () async {
    final fr = await AppLocalizations.delegate.load(const Locale('fr'));
    final record =
        PresenceRecord.build(trips: trips, asOf: DateTime(2025, 6, 1));
    final bytes = await RecordExporter.buildPdf(
      record,
      strings: fr,
      localeName: 'fr',
    );
    expect(looksLikePdf(bytes), isTrue);
  });

  test('buildPdf emits a valid PDF for the English locale', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final record =
        PresenceRecord.build(trips: trips, asOf: DateTime(2025, 6, 1));
    final bytes = await RecordExporter.buildPdf(
      record,
      strings: en,
      localeName: 'en',
    );
    expect(looksLikePdf(bytes), isTrue);
  });

  test('very long notes and every crossing field still produce a PDF',
      () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    for (final filler in ['a\n', 'W', 'WWWW ', 'word ']) {
      String fill(int n) => (filler * n).substring(0, n);
      final crossing = CrossingInfo(
        timeMinutes: 870,
        timeZone: fill(60),
        location: fill(120),
        meansOfTravel: fill(60),
        carrier: fill(120),
      );
      final record = PresenceRecord.build(
        trips: [
          Trip(
            id: 'long',
            arrivalDate: DateTime(2025, 1, 3),
            departureDate: null,
            status: TripStatus.actual,
            notes: fill(2000),
            arrivalInfo: crossing,
            departureInfo: crossing,
          ),
        ],
        asOf: DateTime(2025, 6, 1),
      );
      final bytes = await RecordExporter.buildPdf(
        record,
        strings: en,
        localeName: 'en',
      );
      expect(looksLikePdf(bytes), isTrue, reason: filler);
    }
  });

  test('a history longer than twenty pages exports', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final record = PresenceRecord.build(
      trips: [
        for (var i = 0; i < 1200; i++)
          Trip(
            id: '$i',
            arrivalDate: DateTime(2010, 1, 1 + i * 2),
            departureDate: DateTime(2010, 1, 1 + i * 2),
            status: TripStatus.actual,
          ),
      ],
      asOf: DateTime(2025, 6, 1),
    );
    final bytes = await RecordExporter.buildPdf(
      record,
      strings: en,
      localeName: 'en',
    );
    expect(looksLikePdf(bytes), isTrue);
  });

  test('the PDF is US Letter and embeds the bundled font', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final bytes = await RecordExporter.buildPdf(
      PresenceRecord.build(trips: trips, asOf: DateTime(2025, 6, 1)),
      strings: en,
      localeName: 'en',
    );
    final text = latin1.decode(bytes);
    expect(text, matches(RegExp(r'/MediaBox\s*\[\s*0 0 612 792')));
    expect(text, contains('Roboto'));
    expect(text, isNot(contains('Helvetica')));
  });

  test('printable text keeps œ, Ÿ, ł and dashes, marks only what is missing',
      () async {
    final fonts = await RecordFonts.load();
    expect(fonts.printable('Sœur Œuvre Ÿ ł – — ’ я'), 'Sœur Œuvre Ÿ ł – — ’ я');
    expect(fonts.printable('⅓ ⅙ a→b'), '1/3 1/6 a>b');
    expect(fonts.printable('a\u202fb\nc'), 'a b\nc');
    expect(fonts.printable('golf 🏌'), 'golf ?');
  });

  test('every page becomes its own image and old exports are cleared',
      () async {
    final temp = await Directory.systemTemp.createTemp('snowbird');
    addTearDown(() => temp.delete(recursive: true));
    Stream<Uint8List> pages(int n) => Stream.fromIterable([
          for (var i = 0; i < n; i++) Uint8List.fromList([i]),
        ]);
    List<String> names(List<File> f) =>
        [for (final x in f) x.uri.pathSegments.last];

    final three = await RecordExporter.writeImages(
      pages(3),
      await RecordExporter.freshExportDir(temp),
    );
    expect(names(three), [
      'us-presence-record-1.png',
      'us-presence-record-2.png',
      'us-presence-record-3.png',
    ]);
    expect(await three[2].readAsBytes(), [2]);

    final one = await RecordExporter.writeImages(
      pages(1),
      await RecordExporter.freshExportDir(temp),
    );
    expect(names(one), ['us-presence-record-1.png']);
    expect(three[2].existsSync(), isFalse);

    expect(
      RecordExporter.writeImages(
        pages(0),
        await RecordExporter.freshExportDir(temp),
      ),
      throwsStateError,
    );
  });

  test('sharing passes a usable popover origin (required on iPad)', () async {
    const origin = Rect.fromLTWH(10, 20, 48, 48);
    await RecordExporter.shareFiles([File('x.png')], 'image/png', origin);
    expect(fake.params!.sharePositionOrigin, origin);
    expect(fake.params!.files!.single.path, 'x.png');
  });

  // EN: No copy of the record may outlive the share: the folder is gone once the
  //     share sheet is done, after a send and after a failure alike, and the
  //     share sheet still saw the file while it existed.
  // FR: Aucune copie de la fiche ne doit survivre au partage : le dossier
  //     disparaît une fois la feuille de partage terminée, après un envoi comme
  //     après un échec, et la feuille a bien vu le fichier tant qu'il existait.
  test('the export folder is deleted after sharing, even when it fails',
      () async {
    final temp = await Directory.systemTemp.createTemp('snowbird');
    addTearDown(() => temp.delete(recursive: true));
    const origin = Rect.fromLTWH(0, 0, 1, 1);

    final dir = await RecordExporter.freshExportDir(temp);
    final file = await RecordExporter.writeText('record', dir);
    await RecordExporter.shareThenDiscard(dir, [file], 'text/plain', origin);
    expect(fake.existedDuringShare, isTrue);
    expect(dir.existsSync(), isFalse);

    // EN: Now the share itself fails, as a platform error would.
    // FR: Maintenant le partage échoue, comme le ferait une erreur de plateforme.
    fake.fail = true;
    final again = await RecordExporter.freshExportDir(temp);
    final second = await RecordExporter.writeText('record', again);
    await expectLater(
      RecordExporter.shareThenDiscard(again, [second], 'text/plain', origin),
      throwsA(isA<StateError>()),
    );
    expect(again.existsSync(), isFalse);

    // EN: Deleting a folder that is already gone is not an error.
    // FR: Supprimer un dossier déjà disparu n'est pas une erreur.
    await RecordExporter.discardExportDir(again);
  });
}

class _FakeShare extends SharePlatform with MockPlatformInterfaceMixin {
  // EN: When true, the share throws, as a platform error would.
  // FR: Si vrai, le partage lève une exception, comme une erreur de plateforme.
  bool fail = false;
  ShareParams? params;

  // EN: Whether every shared file still existed while the share sheet had it.
  // FR: Si chaque fichier partagé existait encore pendant que la feuille l'avait.
  bool? existedDuringShare;
  @override
  Future<ShareResult> share(ShareParams p) async {
    params = p;
    existedDuringShare = [
      for (final f in p.files ?? <XFile>[]) File(f.path).existsSync(),
    ].every((e) => e);
    if (fail) throw StateError('share failed');
    return const ShareResult('', ShareResultStatus.success);
  }
}
