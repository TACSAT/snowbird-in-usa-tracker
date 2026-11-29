// EN: Places and home (sections 6 and 9). The table is automatic by default:
//     every country with recorded days, which is all most people need. Turning
//     that off lets the user choose places (countries or regions, TBL-3), their
//     order (buttons, not dragging, so it works by screen reader and one-handed),
//     each place's counting convention (CNT-1) and whether it shows with no days
//     (TBL-5). The home base is off by default and worded so it is not read as
//     a statement of legal residence (HOM-3).
// FR: Lieux et domicile (sections 6 et 9). Le tableau est automatique par
//     défaut : chaque pays ayant des jours enregistrés, ce qui suffit à la
//     plupart des gens. Désactiver cela permet de choisir les lieux (pays ou
//     régions, TBL-3), leur ordre (des boutons, pas de glisser, pour que cela
//     fonctionne au lecteur d'écran et d'une main), la convention de comptage de
//     chaque lieu (CNT-1) et s'il s'affiche sans jours (TBL-5). Le lieu de
//     résidence est désactivé par défaut et formulé pour ne pas être lu comme
//     une déclaration de résidence légale (HOM-3).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:snowbird_in_usa_tracker/l10n/app_localizations.dart';
import 'package:snowbird_in_usa_tracker/logic/input_limits.dart';
import 'package:snowbird_in_usa_tracker/logic/presence_ledger.dart';
import 'package:snowbird_in_usa_tracker/logic/presence_table.dart';
import 'package:snowbird_in_usa_tracker/models/count_window.dart';
import 'package:snowbird_in_usa_tracker/models/home_base.dart';
import 'package:snowbird_in_usa_tracker/models/place.dart';
import 'package:snowbird_in_usa_tracker/models/tracked_place.dart';
import 'package:snowbird_in_usa_tracker/screens/count_window_label.dart';
import 'package:snowbird_in_usa_tracker/screens/pickers.dart';
import 'package:snowbird_in_usa_tracker/screens/place_names.dart';
import 'package:snowbird_in_usa_tracker/screens/place_picker_screen.dart';
import 'package:snowbird_in_usa_tracker/screens/section_heading.dart';
import 'package:snowbird_in_usa_tracker/screens/value_row.dart';
import 'package:snowbird_in_usa_tracker/services/storage_service.dart';
import 'package:snowbird_in_usa_tracker/state/presence_settings.dart';
import 'package:snowbird_in_usa_tracker/state/trip_repository.dart';

class PlacesSettingsScreen extends StatelessWidget {
  const PlacesSettingsScreen({super.key});

  // EN: Any refused write is reported, never shown as saved.
  // FR: Toute écriture refusée est signalée, jamais montrée comme enregistrée.
  static Future<void> _guard(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final strings = AppLocalizations.of(context);
    try {
      await action();
    } on StorageWriteException {
      messenger.showSnackBar(SnackBar(content: Text(strings.errorSaveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = context.watch<PresenceSettings>();
    final repo = context.watch<TripRepository>();
    final tracked = settings.tracked;
    final dateFmt = DateFormat.yMMMMd(strings.localeName);

    // EN: What the automatic table shows now, to start a chosen list from.
    // FR: Ce que le tableau automatique montre maintenant, pour amorcer une
    //     liste choisie.
    List<Place> automaticPlaces() => [
          for (final entry in PresenceTable.build(
            stays: repo.trips,
            visits: repo.visits,
            home: settings.home,
            today: DateTime.now(),
          ).entries)
            entry.row.place,
        ];

    return Scaffold(
      appBar: AppBar(title: Text(strings.placesSettingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          SectionHeading(
            strings.placesTrackedHeading,
            style: theme.textTheme.titleSmall,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(strings.placesAutomatic),
            subtitle: Text(strings.placesAutomaticHelper),
            value: tracked == null,
            onChanged: (automatic) => _guard(
              context,
              () => settings.setAutomatic(
                automatic,
                initial: automatic ? const [] : automaticPlaces(),
              ),
            ),
          ),
          if (tracked != null) ...[
            for (var i = 0; i < tracked.length; i++)
              _TrackedTile(
                item: tracked[i],
                first: i == 0,
                last: i == tracked.length - 1,
                guard: (action) => _guard(context, action),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: Text(strings.placesAdd),
                onPressed: () async {
                  final picked =
                      await pickPlace(context, recent: repo.recentPlaces());
                  if (picked != null && context.mounted) {
                    await _guard(context, () => settings.addTracked(picked));
                  }
                },
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(strings.conventionExplain, style: theme.textTheme.bodySmall),
          // EN: Said once under the list rather than on every place card: at
          //     large text, repeating it pushed the next place far down.
          // FR: Dit une seule fois sous la liste plutôt que sur chaque carte
          //     de lieu : en grand texte, le répéter repoussait loin le lieu
          //     suivant.
          if (tracked != null) ...[
            const SizedBox(height: 8),
            Text(
              strings.placesWindowExplain,
              style: theme.textTheme.bodySmall,
            ),
          ],
          const Divider(height: 32),
          SectionHeading(
            strings.workHeading,
            style: theme.textTheme.titleSmall,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(strings.workSwitch),
            value: settings.workEnabled,
            onChanged: (on) =>
                _guard(context, () => settings.setWorkEnabled(on)),
          ),
          Text(strings.workExplain, style: theme.textTheme.bodySmall),
          const Divider(height: 32),
          SectionHeading(
            strings.homeHeading,
            style: theme.textTheme.titleSmall,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(strings.homeSwitch),
            value: settings.homeEnabled,
            onChanged: (on) {
              if (on && settings.homePeriods.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(strings.homeNeedPlace)),
                );
                return;
              }
              _guard(context, () => settings.setHomeEnabled(on));
            },
          ),
          Text(strings.homeExplain, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          for (final period in settings.homePeriods)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                strings.homePeriod(
                  placeFullName(strings, period.place),
                  dateFmt.format(period.from),
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: strings.homeRemove,
                onPressed: () =>
                    _guard(context, () => settings.removeHomePeriod(period)),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.home_outlined),
              label: Text(strings.homeAddPeriod),
              onPressed: () => _addHome(context, settings, repo),
            ),
          ),
        ],
      ),
    );
  }

  // EN: A home period is a place and a start date. The date defaults to the
  //     first recorded stay (or today), since the home usually predates it.
  // FR: Une période de domicile est un lieu et une date de début. La date vaut
  //     par défaut le premier séjour enregistré (ou aujourd'hui), car le
  //     domicile le précède généralement.
  Future<void> _addHome(
    BuildContext context,
    PresenceSettings settings,
    TripRepository repo,
  ) async {
    final strings = AppLocalizations.of(context);
    final place = await pickPlace(context, recent: repo.recentPlaces());
    if (place == null || !context.mounted) return;
    final now = DateTime.now();
    final stays = repo.trips;
    final initial = stays.isEmpty ? now : stays.last.arrivalDate;
    final from = await pickDate(
      context,
      initial: initial,
      first: DateTime(InputLimits.minTripYear),
      last: DateTime(now.year, now.month, now.day),
      help: strings.homeFromLabel,
    );
    if (from == null || !context.mounted) return;
    await _guard(
      context,
      () => settings.addHomePeriod(HomePeriod(place: place, from: from)),
    );
  }
}

class _TrackedTile extends StatelessWidget {
  final TrackedPlace item;
  final bool first;
  final bool last;
  final Future<void> Function(Future<void> Function() action) guard;

  const _TrackedTile({
    required this.item,
    required this.first,
    required this.last,
    required this.guard,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final settings = context.read<PresenceSettings>();
    final name = placeFullName(strings, item.place);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_upward),
                  tooltip: '${strings.placesMoveUp}: $name',
                  onPressed: first
                      ? null
                      : () => guard(() => settings.moveTracked(item.place, -1)),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_downward),
                  tooltip: '${strings.placesMoveDown}: $name',
                  onPressed: last
                      ? null
                      : () => guard(() => settings.moveTracked(item.place, 1)),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: '${strings.placesRemove}: $name',
                  onPressed: () =>
                      guard(() => settings.removeTracked(item.place)),
                ),
              ],
            ),
            Text(strings.placesConventionLabel),
            const SizedBox(height: 4),
            SegmentedButton<CountingConvention>(
              segments: [
                ButtonSegment(
                  value: CountingConvention.anyPart,
                  label: Text(strings.conventionAnyPart),
                ),
                ButtonSegment(
                  value: CountingConvention.endOfDay,
                  label: Text(strings.conventionEndOfDay),
                ),
              ],
              selected: {item.convention},
              onSelectionChanged: (s) => guard(
                () =>
                    settings.updateTracked(item.copyWith(convention: s.first)),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(strings.placesPinned),
              value: item.pinned,
              onChanged: (v) =>
                  guard(() => settings.updateTracked(item.copyWith(pinned: v))),
            ),
            // EN: The extra period for this row (TBL-11). Tapping chooses or
            //     changes it; the clear button removes it.
            // FR: La période supplémentaire de cette rangée (TBL-11). Toucher
            //     la choisit ou la change ; le bouton d'effacement la retire.
            ValueRow(
              label: strings.placesWindowLabel,
              value: item.window == null
                  ? strings.placesWindowNone
                  : countWindowLabel(strings, item.window!),
              onTap: () => _chooseWindow(context),
              clearTooltip: '${strings.placesWindowRemove}: $name',
              onClear: item.window == null
                  ? null
                  : () => guard(
                        () =>
                            settings.updateTracked(item.copyWith(window: null)),
                      ),
            ),
          ],
        ),
      ),
    );
  }

  // EN: Choose the kind, then its value: a number of days, or dates through
  //     the shared picker, which never offers a date after today (a period
  //     never reaches past today). Cancelling at any step changes nothing.
  // FR: Choisir la sorte, puis sa valeur : un nombre de jours, ou des dates
  //     avec le sélecteur commun, qui n'offre jamais de date après aujourd'hui
  //     (une période ne dépasse jamais aujourd'hui). Annuler à toute étape ne
  //     change rien.
  Future<void> _chooseWindow(BuildContext context) async {
    final strings = AppLocalizations.of(context);
    final settings = context.read<PresenceSettings>();
    final current = item.window;
    // EN: A bottom sheet with a scrolling list, not a SimpleDialog: at the
    //     largest text on a small phone the dialog was taller than the screen
    //     and its last choices could not be reached (caught by the
    //     accessibility tests). The stay filter uses the same kind of sheet.
    // FR: Une feuille du bas avec une liste qui défile, pas un SimpleDialog :
    //     au plus grand texte sur un petit téléphone, la boîte était plus haute
    //     que l'écran et ses derniers choix étaient inatteignables (relevé par
    //     les tests d'accessibilité). Le filtre des séjours utilise le même
    //     genre de feuille.
    final kind = await showModalBottomSheet<CountWindowKind>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Semantics(
                header: true,
                child: Text(
                  strings.placesWindowLabel,
                  style: Theme.of(sheet).textTheme.titleMedium,
                ),
              ),
            ),
            for (final (value, text) in [
              (CountWindowKind.lastDays, strings.placesWindowLastDaysOption),
              (
                CountWindowKind.twelveMonthsTo,
                strings.placesWindowTwelveMonthsOption,
              ),
              (CountWindowKind.range, strings.placesWindowRangeOption),
            ])
              ListTile(
                title: Text(text),
                onTap: () => Navigator.of(sheet).pop(value),
              ),
          ],
        ),
      ),
    );
    if (kind == null || !context.mounted) return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final earliest = DateTime(InputLimits.minTripYear);
    CountWindow? chosen;
    switch (kind) {
      case CountWindowKind.lastDays:
        final days = await showDialog<int>(
          context: context,
          builder: (_) => _DaysDialog(
            initial: current?.kind == CountWindowKind.lastDays
                ? current!.days
                : CountWindow.suggestedDays,
          ),
        );
        if (days != null) chosen = CountWindow.lastDays(days);
      case CountWindowKind.twelveMonthsTo:
        final end = await pickDate(
          context,
          initial: current?.kind == CountWindowKind.twelveMonthsTo &&
                  !current!.end!.isAfter(today)
              ? current.end!
              : today,
          first: earliest,
          last: today,
          help: strings.placesWindowEndHelp,
        );
        if (end != null) chosen = CountWindow.twelveMonthsTo(end);
      case CountWindowKind.range:
        final wasRange = current?.kind == CountWindowKind.range;
        final from = await pickDate(
          context,
          initial: wasRange && !current!.start!.isAfter(today)
              ? current.start!
              : DateTime(today.year),
          first: earliest,
          last: today,
          help: strings.placesWindowFromHelp,
        );
        if (from == null || !context.mounted) return;
        final to = await pickDate(
          context,
          initial: wasRange &&
                  !current!.end!.isAfter(today) &&
                  !current.end!.isBefore(from)
              ? current.end!
              : today,
          first: from,
          last: today,
          help: strings.placesWindowToHelp,
        );
        if (to != null) chosen = CountWindow.range(from, to);
    }
    final picked = chosen;
    if (picked == null || !context.mounted) return;
    await guard(() => settings.updateTracked(item.copyWith(window: picked)));
  }
}

// EN: Asks for a number of days within the same limits as alert windows. Its
//     own State owns the text controller, so it is disposed with the dialog.
// FR: Demande un nombre de jours dans les mêmes limites que les fenêtres
//     d'alerte. Son propre State possède le contrôleur de texte, qui est donc
//     libéré avec la boîte de dialogue.
class _DaysDialog extends StatefulWidget {
  final int initial;

  const _DaysDialog({required this.initial});

  @override
  State<_DaysDialog> createState() => _DaysDialogState();
}

class _DaysDialogState extends State<_DaysDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: '${widget.initial}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(int.parse(_controller.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AlertDialog(
      // EN: The whole dialog scrolls, title and buttons included, as the move
      //     dialog does: at the largest text it is taller than a small phone.
      //     The label sits above the field, as everywhere in the app: a
      //     floating label is one line and is cut off at large text.
      // FR: Toute la boîte défile, titre et boutons compris, comme la boîte
      //     de changement de lieu : au plus grand texte, elle dépasse un petit
      //     téléphone. L'étiquette est au-dessus du champ, comme partout dans
      //     l'appli : une étiquette flottante tient sur une ligne et est coupée
      //     en grand texte.
      scrollable: true,
      title: Text(strings.placesWindowLastDaysOption),
      content: Form(
        key: _formKey,
        child: MergeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(strings.placesWindowDaysField),
              TextFormField(
                controller: _controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                decoration: const InputDecoration(errorMaxLines: 20),
                validator: (raw) {
                  final value = int.tryParse(raw ?? '');
                  if (value == null ||
                      value < InputLimits.minWindowDays ||
                      value > InputLimits.maxWindowDays) {
                    return strings.alertRangeError(
                      InputLimits.minWindowDays,
                      InputLimits.maxWindowDays,
                    );
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(strings.save)),
      ],
    );
  }
}
