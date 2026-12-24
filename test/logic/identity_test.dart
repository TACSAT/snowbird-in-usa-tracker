// EN: Name, maker and links. The name is provisional, so it is written once in Dart and
//     repeated only in the two native labels; this keeps them in step and makes sure no
//     earlier name or maker is still shown to anyone.
// FR: Nom, auteur et liens. Le nom est provisoire : il est écrit une fois en Dart et
//     répété seulement dans les deux libellés natifs ; ceci les garde d'accord et vérifie
//     qu'aucun ancien nom ou auteur n'est encore montré.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:snowbird_in_usa_tracker/config/app_identity.dart';
import 'package:snowbird_in_usa_tracker/config/app_links.dart';

void main() {
  test('the native labels match the name', () {
    expect(AppIdentity.name, 'SENALOVIRA');
    expect(AppIdentity.maker, 'teagarden.net');
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:label="${AppIdentity.name}"'));
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    for (final key in ['CFBundleDisplayName', 'CFBundleName']) {
      expect(
        plist,
        matches(
          RegExp('<key>$key</key>\\s*<string>${AppIdentity.name}</string>'),
        ),
      );
    }
  });

  // EN: An export declaration made by the owner (store/privacy-forms.md). If the
  //     app's own code ever uses encryption, the answer must be reviewed first.
  // FR: Une déclaration d'exportation faite par le propriétaire
  //     (store/privacy-forms.md). Si le code de l'appli utilise un jour du
  //     chiffrement, il faut d'abord revoir la réponse.
  test('the encryption declaration matches the code', () {
    expect(
      File('ios/Runner/Info.plist').readAsStringSync(),
      matches(
        RegExp(r'<key>ITSAppUsesNonExemptEncryption</key>\s*<false/>'),
      ),
    );
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      expect(
        file.readAsStringSync(),
        isNot(
          matches(
            RegExp('package:(crypto|encrypt|cryptography|pointycastle)/'
                '|HttpClient|SecurityContext|SecureSocket'),
          ),
        ),
        reason: file.path,
      );
    }
  });

  // EN: The stores know the app by this ID alone. After the first upload it can never
  //     change: another ID is another app, without the user's records. It is therefore
  //     written out here, not taken from the name.
  // FR: Les magasins ne connaissent l'appli que par cet identifiant. Après le premier
  //     envoi, il ne peut plus changer : un autre identifiant est une autre appli, sans
  //     les données de l'utilisateur. Il est donc écrit ici en entier, sans dépendre du
  //     nom.
  test('the app ID is the permanent one on both platforms', () {
    const id = 'net.teagarden.senalovira';
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('applicationId = "$id"'));
    expect(gradle, contains('namespace = "$id"'));
    final project =
        File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    expect(
      RegExp('PRODUCT_BUNDLE_IDENTIFIER = (.*);')
          .allMatches(project)
          .map((m) => m[1])
          .toSet(),
      {id, '$id.RunnerTests'},
    );
  });

  test('no shown text hard-codes a name or an earlier maker', () {
    for (final locale in ['en', 'fr', 'es']) {
      final arb = jsonDecode(
        File('lib/l10n/app_$locale.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      for (final MapEntry(:key, :value) in arb.entries) {
        if (key.startsWith('@')) continue;
        for (final banned in [
          'snowbird',
          'senalovira',
          'veidima',
          'veiðima',
        ]) {
          expect(
            (value as String).toLowerCase(),
            isNot(contains(banned)),
            reason: '$locale $key',
          );
        }
      }
    }
  });

  test('public documents name the maker and not the earlier one', () {
    for (final path in [
      'README.md',
      'PRIVACY.md',
      'RELEASING.md',
      'LICENSE',
      '.github/ISSUE_TEMPLATE/config.yml',
    ]) {
      final text = File(path).readAsStringSync();
      expect(text, contains(AppIdentity.maker), reason: path);
      expect(
        text.toLowerCase(),
        isNot(matches(RegExp('vei[dð]ima[dð]ur'))),
        reason: path,
      );
    }
  });

  test('every page is on the maker site, in the app language', () {
    for (final page in AppPage.values) {
      for (final lang in ['en', 'fr', 'es']) {
        final uri = AppLinks.page(page, lang);
        expect(uri.scheme, 'https');
        expect(uri.host, AppIdentity.maker);
        expect(uri.path, startsWith('/apps/days/'));
        expect(uri.queryParameters, {'lang': lang});
        // EN: The path must survive a change of name.
        // FR: Le chemin doit survivre à un changement de nom.
        expect(
          uri.path.toLowerCase(),
          isNot(contains(AppIdentity.name.toLowerCase())),
        );
      }
    }
    expect(
      {for (final p in AppPage.values) AppLinks.page(p, 'en').path},
      hasLength(AppPage.values.length),
    );
  });

  test('the app never asks for a contribution', () {
    // EN: Owner decision, 2026-12-24: outside the United States, Apple does not
    //     clearly allow a link to another way to pay. Read both stores' rules
    //     again before removing this test (PLAN.md, Donations).
    // FR: Décision du propriétaire, 2026-12-24 : hors des États-Unis, Apple
    //     n'autorise pas clairement un lien vers un autre moyen de paiement.
    //     Relire les règles des deux magasins avant de retirer ce test
    //     (PLAN.md, Donations).
    for (final lang in ['en', 'fr', 'es']) {
      final words = File('lib/l10n/app_$lang.arb').readAsStringSync();
      expect(
        words.toLowerCase(),
        isNot(matches(RegExp('contribu|donat|donaci|faire un don'))),
        reason: lang,
      );
    }
    for (final page in AppPage.values) {
      expect(page.name, isNot(contains('contribut')));
    }
  });

  test('the link checker covers exactly the pages the app opens', () {
    final script = File('tools/check_links.sh').readAsStringSync();
    for (final page in AppPage.values) {
      expect(script, contains(AppLinks.page(page, 'en').path));
    }
    expect('/apps/days/'.allMatches(script).length, AppPage.values.length);
  });
}
