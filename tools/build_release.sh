#!/usr/bin/env bash
# EN: Builds the files for the stores, after every check in RELEASING.md. It uploads
#     nothing and never asks for a password: signing uses the owner's own
#     android/key.properties and Xcode account.
#     Usage: tools/build_release.sh check          checks only, builds nothing
#            tools/build_release.sh android        app bundle for Google Play
#            tools/build_release.sh ios            app file for TestFlight
# FR: Construit les fichiers pour les magasins, après chaque vérification de RELEASING.md.
#     N'envoie rien et ne demande jamais de mot de passe : la signature utilise le
#     android/key.properties et le compte Xcode du propriétaire.
#     Usage : tools/build_release.sh check         vérifications seulement
#             tools/build_release.sh android       app bundle pour Google Play
#             tools/build_release.sh ios           fichier de l'appli pour TestFlight
set -euo pipefail
cd "$(dirname "$0")/.."
target="${1:-}"
case "$target" in check|android|ios) ;; *) echo "usage: $0 check|android|ios" >&2; exit 2 ;; esac
stop() { echo "STOP: $*" >&2; exit 1; }

version="$(sed -n 's/^version: *//p' pubspec.yaml)"
echo "SENALOVIRA $version, commit $(git rev-parse --short HEAD)"

# EN: What goes to a store must be exactly a commit that can be found again, and a build
#     number is accepted only once. After an upload, tag it: git tag "store/<version>".
# FR: Ce qui va dans un magasin doit être exactement un commit que l'on peut retrouver, et
#     un numéro de build n'est accepté qu'une fois. Après un envoi, l'étiqueter :
#     git tag "store/<version>".
[[ -z "$(git status --porcelain)" ]] || stop "there are uncommitted changes."
if git rev-parse -q --verify "refs/tags/store/$version" >/dev/null; then
  stop "$version was already uploaded: raise version: in pubspec.yaml."
fi

# EN: The release build falls back to the debug key so that CI can build. That must never
#     happen here, so look before spending minutes on a build.
# FR: Le build de release retombe sur la clé de débogage pour que la CI puisse construire.
#     Cela ne doit jamais arriver ici ; vérifier avant de passer des minutes à construire.
if [[ "$target" == android && ! -e android/key.properties ]]; then
  stop "android/key.properties is missing (see RELEASING.md, Android upload key)."
fi

# EN: These do not depend on each other, so they run together.
# FR: Ces vérifications sont indépendantes ; elles tournent donc ensemble.
logs="$(mktemp -d)"
trap 'rm -rf "$logs"' EXIT
names=(format analyze links ios_project)
dart format --output=none --set-exit-if-changed lib test integration_test >"$logs/format" 2>&1 & pids=($!)
flutter analyze >"$logs/analyze" 2>&1 & pids+=($!)
tools/check_links.sh >"$logs/links" 2>&1 & pids+=($!)
tools/check_ios_project.sh >"$logs/ios_project" 2>&1 & pids+=($!)
failed=0
for i in "${!pids[@]}"; do
  if wait "${pids[$i]}"; then echo "ok   ${names[$i]}"; else
    echo "FAIL ${names[$i]}"; tail -15 "$logs/${names[$i]}"; failed=1
  fi
done
flutter test --reporter failures-only >"$logs/tests" 2>&1 && echo "ok   tests" || {
  echo "FAIL tests"; tail -30 "$logs/tests"; failed=1; }
[[ "$failed" == 0 ]] || stop "a check failed."

# EN: Allowed for testers, not for the public: say so every time.
# FR: Permis pour les testeurs, pas pour le public : le rappeler à chaque fois.
grep -q '"translationDraftNote": ""' lib/l10n/app_es.arb ||
  echo "NOTE the Spanish is still marked as a draft: testers only, not the public release."
grep -qE '\*\*(DRAFT|ÉBAUCHE|BORRADOR)' PRIVACY.md &&
  echo "NOTE PRIVACY.md is still marked as a draft."

if [[ "$target" == android ]]; then
  sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
  apksigner="$(find "$sdk/build-tools" -name apksigner -type f | sort -V | tail -1)"
  [[ -x "$apksigner" ]] || stop "apksigner not found under $sdk."
  studio="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
  [[ -n "${JAVA_HOME:-}" || ! -d "$studio" ]] || export JAVA_HOME="$studio"
  # EN: The bundle goes to Google; the APK comes from the same code and settings, and is
  #     what the permission and signature tools can read.
  # FR: Le bundle va à Google ; l'APK vient du même code et des mêmes réglages, et c'est
  #     lui que lisent les outils de permissions et de signature.
  flutter build appbundle --release
  flutter build apk --release
  aab=build/app/outputs/bundle/release/app-release.aab
  apk=build/app/outputs/flutter-apk/app-release.apk
  tools/check_apk_permissions.sh "$apk"
  python3 tools/check_16kb.py "$aab"
  certs="$("$apksigner" verify --print-certs "$apk")" || stop "the APK signature is not valid."
  bundle="$("${JAVA_HOME:+$JAVA_HOME/bin/}keytool" -printcert -jarfile "$aab")" || stop "the bundle is not signed."
  if grep -q 'Android Debug' <<<"$certs$bundle"; then stop "signed with the debug key."; fi
  echo "READY $aab"
elif [[ "$target" == ios ]]; then
  flutter build ipa --release --export-options-plist=ios/ExportOptions.plist
  echo "READY $(ls build/ios/ipa/*.ipa)"
fi
[[ "$target" == check ]] || echo "After the upload: git tag 'store/$version' && git push origin 'store/$version'"
