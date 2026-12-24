#!/usr/bin/env bash
# EN: Times the app with 2,000 and 10,000 stays (integration_test/speed_pass_test.dart)
#     and leaves the times in build/device_pass/speed_<ios|android>.json. Use an OLD PHONE:
#     only that answers decision 8 (FEA-6). It clears the app's data on that device first.
#     Usage: tools/speed_pass.sh <device id> [--debug]   (--debug for an iOS simulator, which
#     cannot run profile mode; its times mean little)
# FR: Chronomètre l'appli avec 2 000 et 10 000 séjours et laisse les temps dans
#     build/device_pass/speed_<ios|android>.json. À lancer sur un VIEUX TÉLÉPHONE : lui seul
#     répond à la décision 8 (FEA-6). Elle efface d'abord les données de l'appli sur cet
#     appareil. Usage : tools/speed_pass.sh <id de l'appareil> [--debug]   (--debug pour un
#     simulateur iOS, qui ne peut pas utiliser le mode profile ; ses temps ne disent pas
#     grand-chose)
set -euo pipefail
device="${1:?usage: $0 <device id> [--debug]}"
mode="${2:---profile}"
cd "$(dirname "$0")/.."
flutter drive "$mode" \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/speed_pass_test.dart \
  -d "$device"
