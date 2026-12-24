# Device passes (simulators)

## Three-language pass, 2026-12-24

| | |
|---|---|
| **Build** | branch `phase-2-testing`, from `main` `60cde6a` |
| **Devices** | iPhone 17e simulator (iOS 27.2), `pixel_test` emulator (Android 16) |
| **How** | `tools/device_pass.sh`, `tools/lock_pass.sh`, `tools/speed_pass.sh` |

| Check | iOS | Android |
|---|---|---|
| Every screen in EN, FR and ES, then again at the largest app text, dark, high contrast (92 captures each) | Pass; ES and FR reviewed | Pass; key screens reviewed |
| PDF, page image and text of all places and US-only, in EN, FR and ES | Pass, reviewed | Pass |
| Old schema 2 trips load; one-time note shown | Pass | Pass |
| Real Face ID check | Pass | Not tried |

**Found and fixed**

- The record shared as an image had a transparent page on iOS, so its black text vanished in any
  app that shows pictures on black. The page is now painted white, and the pass checks it.
- At the largest text, French and Spanish words crossed the round ends of the two-choice buttons
  (Add alert). They now have small corners.
- "Ajouter une visite d'un jour" touched the screen edge. Now "Ajouter une visite"; the Spanish
  is shorter too.
- French lines could start with a lone ";" or ":". Those spaces are now no-break spaces (59
  texts), and `translation_test.dart` checks it.

**Speed, Android emulator on a fast Mac, profile mode (not an old phone)**

| | 2,000 stays | 10,000 stays |
|---|---|---|
| Load, table, first screen | under 0.2 s each | under 0.2 s each |
| Slowest frame while scrolling | 32 ms (1 late of 281) | 11 ms (0 late of 281) |
| Text and both CSV files | under 0.1 s each | about 0.1 s each |
| PDF | 1.7 s | 39 to 44 s |

The PDF grows much faster than the number of stays, so 10,000 is not ready. Keep the limit at
2,000 unless the PDF is reworked. An old phone still has to be measured, at 2,000 too.

**Noted, not changed**

- Both app icons were still Flutter's default, and the About screen showed a snowflake from the
  old name. Replaced later the same day (`tools/make_icons.py`).
- At the largest text on iOS some titles are cut short ("Explorer les jours et ...").

# Step 7 pass, 2026-11-27

| | |
|---|---|
| **Date** | 2026-11-27 |
| **Build** | branch `places-extras` (PR #9), all PRs #3 to #9 stacked |
| **Devices** | iPhone 17e simulator (iOS), `pixel_test` Android emulator |
| **How** | `tools/device_pass.sh <device>` and `tools/lock_pass.sh <iOS simulator>` |
| **Output** | `build/device_pass/` (screenshots, PDF, page images, text, CSV, day-by-day CSV) |

This is the part of Step 7 that simulators can do. It does **not** replace the real-phone
pass or the 4-week trial with travellers (section 16, step 7).

## What ran, and the result

| Check | iOS | Android |
|---|---|---|
| Old schema 2 trips in real storage load as US stays; nothing written by reading; one-time note shown (checklist 7, MIG-1, MIG-4) | Pass | Pass |
| Every new screen, EN and FR, rendered with real fonts (30 captures each) | Pass, reviewed | Pass, key screens reviewed |
| Largest app text, dark, high contrast: main, stay, Explore, export | Pass, reviewed | Pass, reviewed |
| PDF of all places and US-only, EN and FR, laid out and rasterised on the device (checklist 4) | Pass, reviewed | Pass |
| Text, CSV and day-by-day CSV built as the export screen builds them | Pass | Pass |
| Lock screen | Pass | Pass |
| Real Face ID check through `local_auth` (enrolled face, matching face) | Pass; a non-matching face does not pass | Not tried (emulator fingerprint needs a PIN set up by hand) |
| App starts with `FlutterFragmentActivity` and AppCompat themes | n/a | Pass |

## Found and fixed during the pass

- The record printed "Job or contract **(optional)**: ..." (the form's label). Now "Job or contract".
- The record printed "Days worked: 0 days" for stays with no work pattern, and for places with
  none worked. Now shown only where there is a pattern or a day worked; the CSV leaves the cell
  blank for a stay without a pattern.
- A worked day visit read "Travaillés" (plural) in French. Now "Travaillé sur place".

## Noted, not changed

- The main table shows "Worked 0" under places with no day worked, because TBL-12 asks for the
  line on every row when work is on. Could be hidden at zero if preferred.
- "Recent" places are ordered by arrival date, so a planned stay in the future comes first (the
  alert editor then defaults to Mexico in the test data).
- The floating + button covers part of a row's status chip while scrolling (standard Material).
- App bar titles shorten at the largest text ("SENALOVI..."), as before this work.
- French dates read "1 janvier" rather than "1er janvier" (date library); for the French review.

## Still to do on real phones (owner)

From `RELEASING.md`, device checklist: notifications (1 to 3), sharing to other apps and
printing (4), listening with VoiceOver and TalkBack (4, 5), iPad, the system date picker at the
largest system text (5), restoring a phone backup (8). For the new work also: Face ID, Touch ID
or fingerprint and the device code on real phones, the Android launch screen on Android 7 to 8,
and timing a move on a real phone (target under 15 seconds). Then the 4-week trial.
