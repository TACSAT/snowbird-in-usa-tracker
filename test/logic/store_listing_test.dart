// EN: The store texts in store/listing/ must fit each store's limits in every language,
//     say the same things everywhere, and never promise what the app refuses to do.
// FR: Les textes des magasins, dans store/listing/, doivent respecter les limites de
//     chaque magasin dans chaque langue, dire partout la même chose, et ne jamais
//     promettre ce que l'appli refuse de faire.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:snowbird_in_usa_tracker/config/app_identity.dart';

final _heading = RegExp(r'^## (.+) \(max (\d+)( bytes)?\)$');

void main() {
  final fields = <String, List<String>>{};
  final bullets = <String, int>{};

  for (final locale in ['en', 'fr', 'es']) {
    test('$locale fits the stores', () {
      final text = File('store/listing/$locale.md').readAsStringSync();
      final names = <String>[];
      for (final part in text.split(RegExp('^(?=## )', multiLine: true))) {
        final lines = const LineSplitter().convert(part);
        final match = _heading.firstMatch(lines.first);
        if (match == null) continue;
        final value = lines.skip(1).join('\n').trim();
        names.add(match[1]!);
        // EN: Apple counts keywords in bytes on one page and in characters on
        //     another, so the stricter one applies: an accent takes two.
        // FR: Apple compte les mots-clés en octets sur une page et en caractères
        //     sur une autre ; on applique le plus strict : un accent en prend deux.
        final size =
            match[3] == null ? value.length : utf8.encode(value).length;
        expect(size, inInclusiveRange(2, int.parse(match[2]!)), reason: part);
        // EN: Apple refuses texts that name another platform, and one text
        //     serves both stores.
        // FR: Apple refuse un texte qui nomme une autre plateforme, et un seul
        //     texte sert aux deux magasins.
        for (final word in ['android', 'google', 'iphone', 'icloud', 'apple']) {
          expect(value.toLowerCase(), isNot(contains(word)));
        }
        if (match[1]!.endsWith('name')) {
          expect(value, startsWith(AppIdentity.name));
        }
        if (match[1] == 'Both: description') {
          bullets[locale] = '•'.allMatches(value).length;
          expect(value, contains(AppIdentity.maker));
        }
      }
      fields[locale] = names;
      expect(names, hasLength(7));
    });
  }

  test('every language has the same fields and points', () {
    expect(fields['fr'], fields['en']);
    expect(fields['es'], fields['en']);
    expect(bullets.values.toSet(), hasLength(1));
  });
}
