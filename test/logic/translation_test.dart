// EN: Every language must hold every text. The generator silently shows English for a
//     missing one, so only a test stops a half-translated screen from being released.
// FR: Chaque langue doit contenir chaque texte. Le générateur affiche en silence l'anglais
//     pour un texte absent ; seul un test empêche de publier un écran à moitié traduit.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:snowbird_in_usa_tracker/l10n/app_localizations.dart';

Map<String, String> _texts(String locale) {
  final arb = jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
      as Map<String, dynamic>;
  return {
    for (final MapEntry(:key, :value) in arb.entries)
      if (!key.startsWith('@')) key: value as String,
  };
}

// EN: The names in braces, and the codes of a "select" such as the place names.
// FR: Les noms entre accolades, et les codes d'un « select » comme les noms de lieux.
Set<String> _names(String text) => {
      for (final m in RegExp(r'\{(\w+)[,}]').allMatches(text)) m[1]!,
    };
Set<String> _codes(String text) => text.contains(', select,')
    ? {for (final m in RegExp(r'(\w+)\{').allMatches(text)) m[1]!}
    : {};

void main() {
  final english = _texts('en');
  for (final locale in AppLocalizations.supportedLocales) {
    final code = locale.languageCode;
    test('complete, with the same placeholders: $code', () {
      final texts = _texts(code);
      expect(texts.keys.toSet(), english.keys.toSet());
      for (final MapEntry(:key, :value) in english.entries) {
        final text = texts[key]!;
        if (key != 'translationDraftNote') {
          expect(text.trim(), isNotEmpty, reason: key);
        }
        // EN: Place names are compared by code; a name in braces is a text there.
        // FR: Les lieux se comparent par code ; entre accolades, c'est là un texte.
        if (_codes(value).isEmpty) {
          expect(_names(text), _names(value), reason: key);
        }
        expect(_codes(text), _codes(value), reason: key);
      }
    });
  }

  // EN: Until a fluent person has reviewed the Spanish (LNG-2), both the language's name and
  //     the note say it is a draft. They must go together, never one alone.
  // FR: Tant qu'une personne qui maîtrise l'espagnol ne l'a pas révisé (LNG-2), le nom de la
  //     langue et la mention disent que c'est une ébauche. Les retirer ensemble, jamais une
  //     seule.
  test('the Spanish draft label and note go together', () {
    final spanish = _texts('es');
    final noted = spanish['translationDraftNote']!.isNotEmpty;
    for (final code in ['en', 'fr', 'es']) {
      expect(_texts(code)['languageSpanish'] != 'Español', noted, reason: code);
    }
    expect(english['translationDraftNote'], isEmpty);
  });

  // EN: French puts a space before ; : ! ? and inside « ». An ordinary space there can
  //     start a line with the lone sign, so it must be a no-break space (U+00A0).
  // FR: Le français met une espace avant ; : ! ? et dans les « ». Une espace ordinaire
  //     peut y faire commencer une ligne par le signe seul ; il faut donc une espace
  //     insécable (U+00A0).
  test('French punctuation never starts a line', () {
    _texts('fr').forEach((key, text) {
      expect(text, isNot(matches(RegExp('( [;:!?»])|(« )'))), reason: key);
    });
  });

  test('the iOS prompts exist in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final file =
          File('ios/Runner/${locale.languageCode}.lproj/InfoPlist.strings');
      expect(
        file.readAsStringSync(),
        contains('"NSFaceIDUsageDescription" = "'),
      );
    }
  });
}
