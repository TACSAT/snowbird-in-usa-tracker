# Releasing SENALOVIRA (working name)

Created and maintained by teagarden.net

## Before the first release (owner)

- [ ] teagarden.net app pages live: `tools/check_links.sh` passes.
- [ ] Final name chosen, and checked for trademark and store conflicts. To change it, edit
      `lib/config/app_identity.dart` and the two native labels.
      **Settle this before the first upload, even a test one:** the app ID,
      `net.teagarden.senalovira`, contains the name and is permanent from then on.
- [x] Contribution link: checked against both stores' rules on 2026-12-24 and removed from the
      app (see PLAN.md, Donations).
- [x] App icon for iOS and Android: `tools/make_icons.py` draws every size, the iPhone launch image and
      `store/play-icon-512.png` for the Google Play listing.
- [ ] Review the French wording.
- [ ] Review the Spanish wording (a fluent person, LNG-2), then remove the draft markers: set
      `languageSpanish` to "Español" and empty `translationDraftNote`. Testers may see the
      draft; the public release may not go out with it.
- [ ] Review `PRIVACY.md`, then publish it at a public URL for both store listings.
      It has the privacy contact Google requires.
- [ ] **On the day of the first tester release:** replace the effective date in `PRIVACY.md`
      (en, fr, es) with that day's date, and show the same date on the teagarden.net privacy page.
- [ ] Check and submit the store forms: draft answers in `store/privacy-forms.md`.
- [ ] Store pictures: `store/screenshots/` (not in git; `tools/store_shots.py` makes them again).
      Build with `--target=integration_test/store_shots_test.dart` (`flutter build ios --simulator
      --debug`, `flutter build apk --debug`), run `capture` for the 6.9-inch iPhone, the 13-inch
      iPad and Android, then `compose`. It clears the app's data on that device. Retake them if a
      screen, a translation or the name changes.
- [ ] Create and back up the Android upload key (below).
- [ ] Apple Developer Program and Google Play Developer accounts.
- [ ] Review the store texts in `store/listing/` (en, fr, es). The French and Spanish need a
      fluent person, like the app.
- [ ] Store descriptions, README, `PRIVACY.md`, the in-app text and the teagarden.net pages
      all describe the same app: days by place, optional days worked, and a personal record
      kept by the user (not verified evidence or an official document).
- [ ] Complete the device checklist (below).

## Android upload key

Run this yourself, outside the repository. `keytool` prompts for the passwords.

```bash
mkdir -p ~/keys
keytool -genkeypair -v -keystore ~/keys/app-upload.jks \
  -alias upload -keyalg RSA -keysize 4096 -validity 10000
```

Back the file up in two places, and keep its password in a password manager. Then create
`android/key.properties` (gitignored, never commit it):

```properties
storeFile=/absolute/path/to/app-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

This repository sits in an iCloud-synced folder, so `key.properties` would sync too. If you
do not want that, keep the real file elsewhere and symlink it.

## Every release

1. Raise `version:` in `pubspec.yaml`: the name when the app changes for users, the build number
   (after the `+`) for every upload. A store accepts a build number only once.
2. Commit, and wait for CI to pass on `main`.
3. `tools/build_release.sh android` and `tools/build_release.sh ios`. They run every check (code,
   tests, links, permissions, 16 KB memory pages, signature), stop on the first problem, and
   leave the files under `build/`. They upload nothing. `tools/build_release.sh check` only checks.
4. Upload the files yourself: the `.aab` in Play Console, the `.ipa` with Apple's Transporter app.
5. Tag the uploaded commit, as the script says: it then refuses to use that version again.

`ios/ExportOptions.plist` holds the App Store packaging settings; signing uses your own account in
Xcode. Store requirements checked on 2026-12-24: Google wants Android 16 (API 36) and 16 KB pages;
Apple wants the iOS 26 SDK or later. The app meets all three.

## Device checklist (iPhone, iPad, Android)

Before the real phones, run the simulator pass: `tools/device_pass.sh <device id>` (captures
every screen in EN, FR and ES and builds every export into `build/device_pass/`) and, on an iOS
simulator, `tools/lock_pass.sh <udid>` (real Face ID check). On an old phone,
`tools/speed_pass.sh <device id>` times 2,000 and 10,000 stays. All of these clear the app's
data on that device. Results: `DEVICE-PASS.md`.

1. First alert: permission prompt appears; the alert arrives with the app closed and open.
2. Deny permission, then switch the alert off and on.
3. Change the time zone and reopen; a delivered alert stays in the tray.
4. Share the PDF, plain text, a multi-page PNG and the CSV, and print. Listen to the text
   file with VoiceOver and TalkBack. iPad especially.
5. Largest text with VoiceOver and TalkBack, in English, French and Spanish; open a date picker.
   Repeat with high contrast on, in light and dark.
6. Run a what-if, then save it as a planned trip.
7. Upgrade over the previous version and confirm the old trips load.
8. Restore a phone backup and confirm the trips and alerts return.
