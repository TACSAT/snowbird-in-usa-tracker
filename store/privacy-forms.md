# Store privacy and content forms: draft answers

Draft, 2026-12-24, for version 1.0.0. The owner checks and submits them; they are statements
made to Apple and Google in the owner's name. Review them again whenever a feature or a library
is added. Forms change: if a question is not here, stop and check it.

## What the answers rest on

| Fact | Evidence |
|---|---|
| The Android app cannot use the internet | `tools/check_apk_permissions.sh` on the release APK, also in CI |
| No advertising, analytics or crash-report library | `pubspec.yaml` |
| No library in the iOS app declares collected data or tracking | the eight `PrivacyInfo.xcprivacy` files in the built app (seven plugins and Flutter) |
| No location, contacts, photos, camera or microphone access | `Info.plist` asks only for Face ID; the APK allowlist has none of them |
| The only thing sent anywhere is the app's language, in the address of a teagarden.net page the user taps | `lib/config/app_links.dart`, opened in the browser |

iOS has no internet permission to withhold, so there the claim rests on the code and libraries.

## Apple: App Privacy

| Question | Answer |
|---|---|
| Privacy policy URL | `https://teagarden.net/apps/days/privacy?lang=en` (`fr`, `es` for the other languages) |
| User privacy choices URL (optional) | Leave empty |
| Do you or your partners collect data from this app? | **No.** The listing then shows "Data Not Collected" |
| Tracking | None |

Why: Apple defines collecting as sending data off the device so that the developer or a partner
can keep it beyond the request. Nothing is sent. A file the user shares goes where the user
sends it, and a phone backup belongs to the user's own account; neither reaches us.

## Apple: encryption

**Proposed: no non-exempt encryption** (`ITSAppUsesNonExemptEncryption` = `false`). The app
encrypts nothing itself; one library makes ordinary checksums. Without this key Apple asks at
every upload. Not added yet: it is an export declaration, so the owner decides.

## Apple: age rating

Answer **No** or **None** to everything: violence, sexual content, language, drugs, gambling,
contests, horror, medical or wellness topics, advertising, messaging, social media, content shared
between users, shared location, dating, unrestricted web access (links open in the phone's own
browser), parental controls and age checks. Expected result: 4+.

## Google: Data safety

| Question | Answer |
|---|---|
| Does the app collect or share any of the required user data types? | **No** |
| Encrypted in transit; ways to ask for deletion | Not applicable if not asked. If asked: nothing is sent, and the user deletes everything in the app or by uninstalling it |
| Account creation | The app has no accounts |

Why: Google does not count data handled only on the device, nor a transfer the user starts and
expects. Internal testing does not need this form; closed testing does.

## Google: App content

| Declaration | Answer |
|---|---|
| Privacy policy | The same address as above |
| Ads | No ads |
| Advertising ID | Not used |
| App access | Everything is available without a login. The app lock is optional and off |
| Target audience | **18 and over** (proposed: it is made for adults, and this keeps it outside the rules for children's apps) |
| Content rating | Utility. No to every content question; users cannot contact each other or share location through the app |
| Health apps | No health features |
| Financial features | None. The US Substantial Presence figure is a day count, not a financial service |
| Government app, news app | No |

The exact wording of the last three was not confirmed; read them in Play Console.

## Fix before closed testing: the privacy policy

Google asks for a privacy contact, how data is protected, and how long it is kept. Neither
`PRIVACY.md` nor the live page gives a contact, and `PRIVACY.md` is still marked as a draft with
no date. Proposed additions, in every language (French and Spanish need review):

> - **Protection:** your records are kept in the app's private storage on your phone, protected
>   by the phone's own security. You can also lock the app.
> - **How long:** your records stay until you delete them. We hold none, so we have nothing to
>   keep or delete.
> - **Questions about privacy:** write to teagarden.net through https://teagarden.net/contact.
>   Please do not include travel dates or passport numbers.

> - **Protection :** vos données sont gardées dans l'espace privé de l'appli sur votre téléphone,
>   protégé par la sécurité du téléphone. Vous pouvez aussi verrouiller l'appli.
> - **Durée :** vos données restent jusqu'à ce que vous les supprimiez. Nous n'en détenons
>   aucune ; nous n'avons donc rien à conserver ni à supprimer.
> - **Questions sur la confidentialité :** écrivez à teagarden.net à
>   https://teagarden.net/contact. N'indiquez ni dates de voyage ni numéro de passeport.

> - **Protección:** sus registros se guardan en el espacio privado de la app en su teléfono,
>   protegido por la seguridad del propio teléfono. También puede bloquear la app.
> - **Por cuánto tiempo:** sus registros se quedan hasta que usted los borre. Nosotros no tenemos
>   ninguno, así que no hay nada que conservar ni borrar.
> - **Preguntas sobre privacidad:** escriba a teagarden.net en https://teagarden.net/contact.
>   No incluya fechas de viaje ni números de pasaporte.

## Owner decisions

1. Use the teagarden.net contact form as the privacy contact?
2. Approve "no non-exempt encryption"?
3. Target audience 18 and over?
4. The policy's effective date.

## Sources (read 2026-12-24)

- Apple: [app privacy details](https://developer.apple.com/app-store/app-privacy-details/),
  [encryption key](https://developer.apple.com/documentation/bundleresources/information-property-list/itsappusesnonexemptencryption),
  [age ratings](https://developer.apple.com/news/?id=ks775ehf),
  [social media questions](https://developer.apple.com/news/?id=tlur8uvi)
- Google: [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en),
  [user data policy](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en),
  [app review preparation](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en)
