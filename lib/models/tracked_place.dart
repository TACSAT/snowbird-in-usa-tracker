// EN: A place the user chose to show in the Days present table (TBL-4), with the
//     counting convention they chose for it (CNT-1) and whether it is shown even
//     with no days (TBL-5, "pinned").
// FR: Un lieu que l'utilisateur a choisi d'afficher dans le tableau des jours de
//     présence (TBL-4), avec la convention de comptage choisie pour lui (CNT-1)
//     et le fait qu'il soit affiché même sans aucun jour (TBL-5, « épinglé »).
// EN: It may also carry one extra counting period for its row (TBL-11), shown
//     beside this calendar year and the last 365 days. Older versions ignore the
//     extra "window" key, so no schema change is needed: they simply show no
//     extra period.
// FR: Il peut aussi porter une période de comptage supplémentaire pour sa
//     rangée (TBL-11), affichée à côté de cette année civile et des 365 derniers
//     jours. Les versions plus anciennes ignorent la clé « window »
//     supplémentaire ; aucun changement de schéma n'est donc nécessaire : elles
//     n'affichent simplement aucune période supplémentaire.

import 'package:snowbird_in_usa_tracker/logic/presence_ledger.dart';
import 'package:snowbird_in_usa_tracker/models/count_window.dart';
import 'package:snowbird_in_usa_tracker/models/place.dart';

class TrackedPlace {
  final Place place;
  final CountingConvention convention;
  final bool pinned;
  final CountWindow? window;

  const TrackedPlace(
    this.place, {
    this.convention = CountingConvention.anyPart,
    this.pinned = false,
    this.window,
  });

  // EN: [window] uses a sentinel so a caller can clear it by passing null,
  //     while leaving it out keeps the current one.
  // FR: [window] utilise une sentinelle afin qu'un appelant puisse l'effacer
  //     en passant null, tandis que l'omettre garde l'actuelle.
  TrackedPlace copyWith({
    CountingConvention? convention,
    bool? pinned,
    Object? window = _keep,
  }) =>
      TrackedPlace(
        place,
        convention: convention ?? this.convention,
        pinned: pinned ?? this.pinned,
        window: window == _keep ? this.window : window as CountWindow?,
      );

  Map<String, dynamic> toJson() => {
        'place': place.code,
        'convention': convention.name,
        'pinned': pinned,
        if (window != null) 'window': window!.toJson(),
      };

  // EN: A bad entry throws; the caller then falls back to the automatic list,
  //     which loses only a preference, never a record.
  // FR: Une entrée invalide lève une exception ; l'appelant revient alors à la
  //     liste automatique, ce qui ne perd qu'une préférence, jamais un relevé.
  factory TrackedPlace.fromJson(Map<String, dynamic> json) {
    final place = json['place'];
    final convention = json['convention'];
    final pinned = json['pinned'];
    if (place is! String || convention is! String || pinned is! bool) {
      throw const FormatException('Tracked place needs place, convention.');
    }
    return TrackedPlace(
      Place.parse(place),
      convention: CountingConvention.values.byName(convention),
      pinned: pinned,
      window: CountWindow.fromJson(json['window']),
    );
  }
}

// EN: Marks "argument not given" in copyWith, distinct from an explicit null.
// FR: Marque « argument non fourni » dans copyWith, distinct d'un null explicite.
const Object _keep = Object();
