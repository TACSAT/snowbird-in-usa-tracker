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

**No non-exempt encryption** (`ITSAppUsesNonExemptEncryption` = `false` in `Info.plist`). Owner
decision, 2026-12-24. With this key Apple does not ask at every upload.

What it rests on: the app's code encrypts nothing and makes no network connection. Two libraries
(`pdf`, `uuid`) make ordinary checksums. The app lock uses the phone's own check. The Flutter
engine contains BoringSSL, a standard library for secure web connections, as every Flutter app
does; this app never uses it. Review the answer if a feature ever encrypts or connects.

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
| Target audience | **18 and over** (owner decision, 2026-12-24: it is made for adults, and this keeps it outside the rules for children's apps) |
| Content rating | Utility. No to every content question; users cannot contact each other or share location through the app |
| Health apps | No health features |
| Financial features | None. The US Substantial Presence figure is a day count, not a financial service |
| Government app, news app | No |

The exact wording of the last three was not confirmed; read them in Play Console.

## Before closed testing: the privacy policy

Google asks for a privacy contact, how data is protected, and how long it is kept. `PRIVACY.md`
and the teagarden.net page now say all three, in English, French and Spanish (added 2026-12-24;
the contact is the teagarden.net contact page). Still to do: a fluent review of the French and
Spanish, and, on the day of the first tester release, the actual date (see `RELEASING.md`).

## Owner decisions

Made on 2026-12-24: no non-exempt encryption; target audience 18 and over; the privacy policy
takes effect on the day the first test version is released to testers.

## Sources (read 2026-12-24)

- Apple: [app privacy details](https://developer.apple.com/app-store/app-privacy-details/),
  [encryption key](https://developer.apple.com/documentation/bundleresources/information-property-list/itsappusesnonexemptencryption),
  [age ratings](https://developer.apple.com/news/?id=ks775ehf),
  [social media questions](https://developer.apple.com/news/?id=tlur8uvi)
- Google: [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en),
  [user data policy](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en),
  [app review preparation](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en)
