# CLAUDE.md — SENALOVIRA (working name; folder SENALOVIRA, repository snowbird)

Privacy-first, **on-device** Flutter app: a record-keeper and planner for US-days
(snowbirds logging past trips, sketching planned ones, seeing day counts over any
window). Free, open source. **`PLAN.md` is the authoritative scope document** —
read it before adding features; this file covers day-to-day operating rules.

## Positioning invariants (the product IS these — never drift)

The dividing line (per PLAN.md, revised 2026-07-10) is **verdicts vs. arithmetic**:
the app never judges, but it computes any published formula the user could do by hand.

1. **Calculator and logbook, not an adviser.** No verdicts, no app-imposed limits,
   no judgment-laden alerts or "over the limit" colouring — there is no honest
   cumulative limit to enforce (the "180-day rule" is a myth; see PLAN.md). Counts
   are neutral numbers. **In scope as arithmetic:** the IRS Substantial Presence
   figure (published formula, shown neutrally with a disclaimer) and thresholds the
   *user* defines themselves (the app ships with none built in). User-created
   thresholds may carry **opt-in local notifications** (user picks the value, the
   window, and the delivery timing — on the day at a chosen local time, or
   hours/days ahead). Zero defaults, neutral wording, and every numeric input is
   hard-capped (`InputLimits`) at entry and at deserialisation.
2. **No legal / tax / immigration advice.** Never render a verdict on whether a
   trip is "safe."
3. **No accounts, no cloud, no data collection, no background location.** All data
   stays on-device; no network calls in the data path. `uuid` exists precisely so
   IDs are generated locally. This is also the brand: this app is the first of a
   planned family of **secure-by-design** apps (see PLAN.md → Strategic context),
   so this invariant outranks any feature that would bend it.
4. **Data durability rides the OS phone backup — the app ships no bespoke backup
   feature.** Store data where iCloud/Google device backup captures it (never flag
   "exclude from backup"; keep Android `allowBackup` on) so it survives a phone
   migration, but build no in-app backup/restore/export-for-backup or cloud option:
   the record is sensitive (places over time, home base, days worked, notes), which is
   exactly why it stays on the device and nothing is ever sent to the developer; the OS
   backup is the user's own choice, under the user's own account (see PLAN.md → FR-11 /
   NFR-1). The flagship Presence Record export (#5) is a deliverable, not the backup
   mechanism.
5. **The "US Presence Record" (image / PDF / CSV export) is the flagship feature**,
   not a nice-to-have — it leads the store listing and every screenshot.

## Code style (hard rules)

- **Every code comment is bilingual — English first, then French — and verbose**,
  explaining intent and the "why", not restating the line:
  ```dart
  // EN: Count only days marked as "actual" so planned trips never inflate the total.
  // FR: Ne compter que les jours marqués « réels » afin que les voyages planifiés
  //     ne gonflent jamais le total.
  ```
  Applies to all Dart/code files. Existing files follow it — match them.
- **Creator and maintainer is `teagarden.net`** (since 2026-11-25) in the README, About
  screen, LICENSE, exports and store listings; no personal name.
- **The app name is provisional: `SENALOVIRA`.** It lives in `lib/config/app_identity.dart`
  and the two native labels, never in ARB text (use `{appName}`). Storage keys, the Dart
  package and the repository name keep `snowbird` and must not follow the name, and the build
  symlink target keeps it too. The local folder was renamed `SENALOVIRA` on 2026-11-28.
- **The app ID is `net.teagarden.senalovira`** on iOS and Android (owner decision,
  2026-12-24): `applicationId`, `namespace`, the Kotlin package and folder, and the Xcode
  bundle identifier. It becomes **permanent at the first upload** to either store: settle the
  name first, and never change it afterwards, even if the name changes
  (`test/logic/identity_test.dart` checks it).
- **Icons come from `tools/make_icons.py`** (option B3, 2026-12-24): edit the numbers there and
  rerun, never the image files. Android alerts use `ic_notification`, named only in Dart, so
  `res/raw/keep.xml` must keep it or release builds drop it.
- **Links never name the app** (`teagarden.net/apps/days/...`): installed apps cannot
  change them. Site requirements live in the workspace repo,
  `Projects/Web-Sites/teagarden.net/REQUIREMENTS-app-hub.md`.
- User-facing strings go through l10n: add to `lib/l10n/app_en.arb`, `app_fr.arb` **and**
  `app_es.arb`, never hard-code them in widgets. `test/logic/translation_test.dart` fails if a
  language misses one. The Face ID prompt is in `ios/Runner/<language>.lproj/InfoPlist.strings`.
- **The Spanish is a draft** (2026-12-24) until a fluent person has reviewed it (LNG-2). It is
  plain Mexican Spanish, "usted"; "estancia" is a stay, "viaje" a journey. Once reviewed, change
  `languageSpanish` to "Español" in all three files and empty `translationDraftNote`.

## Architecture

- `lib/main.dart` / `lib/app.dart` — entry + MaterialApp (localization wiring).
- `lib/models/trip.dart` — Trip model (actual vs planned); a Trip is a "stay" in
  `REQUIREMENTS-places.md` and carries a `Place` (default United States).
- `lib/models/place.dart` — ISO 3166 place codes and the shipped catalogue (no names;
  names go in the ARB files). `day_visit.dart`, `home_base.dart` — engine inputs.
- `lib/logic/day_counter.dart` — day-count math (the correctness-critical core;
  it has the test suite: `test/logic/day_counter_test.dart`). Every method takes a
  `place`, default United States, so US figures and the SPT never include other places.
- `lib/logic/presence_ledger.dart` — the days-by-place engine: a day-by-day ledger
  under "any part of the day" or "end of day", with regions, day visits, home base
  and unrecorded days. Tests: `test/logic/presence_ledger_test.dart` (worked examples,
  random-history invariants) and `test/logic/migration_test.dart` (v2 → v3 against the
  frozen old engine in `test/support/`, which must never be edited).
- `lib/logic/projection.dart` — range counts and the what-if, built on `DayCounter`.
- `lib/logic/presence_record.dart` — the record's data + CSV (fixed English headers by design).
  Scope: all places or one country; the default, United States, is the original US Presence
  Record (proven against frozen copies in `test/support/legacy_presence_record.dart` and
  `legacy_record_text.dart`). Place columns are appended at the END of the CSV; days worked only
  when `includeWork` (never remembered, WRK-8). `toLedgerCsv()` is the day-by-day ledger.
  `screens/export_screen.dart` chooses scope, work opt-in and shows a preview before any format.
- `lib/state/trip_repository.dart` — ChangeNotifier state layer (via `provider`);
  refuses overlapping or future actual trips; saves before changing memory.
- `lib/state/alert_repository.dart` + `lib/services/notification_service.dart` — alerts,
  fired on the crossing day only.
- `lib/services/storage_service.dart` — on-device persistence
  (`shared_preferences`). Stored data carries `schemaVersion`; unreadable data is copied
  to a `.quarantine` key before anything overwrites it. Raise the version on any change
  an older app would misread.
- `lib/screens/` — UI screens. Places: `place_picker_screen.dart` (recent first, search,
  regions), `place_names.dart` (names come from the `placeName` ARB select, keyed by code
  with `-` → `_`), `move_flow.dart` ("I have moved…"), `split_stay_screen.dart`,
  `visits_screen.dart` (day visits, stored under `snowbird.visits.v1`).
- Main screen table: `lib/logic/presence_table.dart` (pure data from `PresenceLedger`)
  drawn by `screens/presence_table_card.dart`. Table and home-base preferences live in
  `state/presence_settings.dart` (`PresenceSettings`, a provider every widget-test wrapper
  must supply) and `screens/places_settings_screen.dart`.
- Other periods per row (TBL-11): `models/count_window.dart` (`CountWindow`: last N days,
  12 months to a date, or a range; never past today) on `TrackedPlace.window`, so only a
  chosen list has them. `PresenceTable` fills `WindowFigures.extra` for the row, its regions,
  "region not recorded" and assumed days, and starts the ledger at the earliest period (the
  ledger counts nothing before its first day). Labels: `screens/count_window_label.dart`.
- Journeys (STY-11): `Trip.journey`, a plain optional name (no separate record, no schema
  change); stays with the same name form one journey. `TripRepository.journeys` (most recent
  first) and `renameJourney` (one saved step; empty removes, an existing name merges).
  `moveOn` and `splitStay` keep the journey. Editor field: `screens/journey_field.dart`
  (suggests used names). The list's "By date / By journey" choice is remembered in
  `PresenceSettings.listByJourney`; headings and rename live in `trip_list_screen.dart`.
  A journey never changes a count and is not exported.
- Days worked: `models/work_plan.dart` (weekday pattern + single-day corrections, read only
  inside the stay) on `Trip.work` and `DayVisit.worked`; the ledger's `workedIn`. Hidden
  everywhere until `PresenceSettings.workEnabled`. Alerts by place: `DayAlert.place /
  convention / measure`; any-part presence stays on `DayCounter`, the rest goes through
  `logic/alert_math.dart`. By-place ranges and what-if: `PlaceRangeCount`, `PlaceWhatIf` in
  `logic/projection.dart` (the US `RangeCount` / `WhatIf` remain, unchanged).
- App lock (WRK-11, off by default): `screens/app_lock_gate.dart` wraps every route from
  `MaterialApp.builder`; it locks at start and on `paused`/`hidden` (never `inactive`, which the
  prompt itself causes). `services/device_auth.dart` is the interface (`LocalDeviceAuth` real,
  tests pass a fake through `SnowBirdApp(deviceAuth:)`). Android needs `FlutterFragmentActivity`
  and AppCompat themes; the APK permission allowlist includes USE_BIOMETRIC and USE_FINGERPRINT.
- What-if: `PlaceWhatIf.computeStops` (several stops, each with an optional `WorkPlan`);
  `compute` is the one-stop case. Weekday chips are shared: `screens/weekday_chips.dart`.
- Counting reads `TripRepository.countedStays` (stays plus each day visit as a one-day
  stay); lists and editors read `trips` / `visits`.
- Localization: `l10n.yaml` + `lib/l10n/*.arb` → generated `AppLocalizations`
  (`flutter: generate: true`).

## Run / verify

```bash
flutter pub get
flutter analyze          # lints per analysis_options.yaml — keep it clean
flutter test             # day-counter tests are the safety net for count changes
flutter run              # simulator/device
tools/check_apk_permissions.sh <apk>   # proves the release APK has no INTERNET
```

**`build/` is a symlink to `~/development/builds/snowbird-in-usa-tracker` — do
not replace it with a real directory.** This repo lives in `~/Documents`, which
is synced by iCloud Drive; the file provider stamps `com.apple.FinderInfo` on
directories it manages (even `*.nosync` ones), and Xcode 26's codesign refuses
to sign a framework bundle carrying that xattr ("resource fork, Finder
information, or similar detritus not allowed" → `flutter build ios` dies with
Xcode status 255). Building through the symlink keeps artifacts outside the
synced tree. If the symlink is missing (fresh clone), recreate it:

```bash
mkdir -p ~/development/builds/snowbird-in-usa-tracker
ln -s ~/development/builds/snowbird-in-usa-tracker build
```

**Never restore `ios/Podfile.lock` or the Xcode project from git after a build**: a lock file
out of step with the installed Pods stops Xcode, though Flutter repairs it silently. Commit
what Flutter changes, and run `tools/check_ios_project.sh`. The minimum iOS version is **15.0**.
If Xcode offers "Update to recommended settings", skip the Pods project (`pod install`
regenerates it) and decline the deployment-target change.

Any change to day-count logic needs a test in `test/logic/day_counter_test.dart`
first — inclusive-date edge cases (arrival day counts, departure day counts,
overlapping windows) are exactly where this app can silently lie to its users.

Release steps, signing and the device checklist: `RELEASING.md`. Run before pushing: CI
(`.github/workflows/ci.yml`) also enforces `dart format`.
