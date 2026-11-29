// EN: The optional journey name of a stay (STY-11), with the names already in
//     use offered as the user types, most recent first, so "Winter 2027" is
//     typed once and then picked. It looks like every other text field of the
//     form (label above, helper below; see LabeledField) and keeps the label
//     for screen readers. The field owns no controller: the editor does, so
//     the value is read at save time like the other fields.
// FR: Le nom de voyage facultatif d'un séjour (STY-11), avec les noms déjà
//     utilisés proposés pendant la saisie, le plus récent en premier, afin
//     qu'« Hiver 2027 » soit saisi une fois puis choisi. Il ressemble à tous
//     les autres champs texte du formulaire (étiquette au-dessus, aide
//     dessous ; voir LabeledField) et garde l'étiquette pour les lecteurs
//     d'écran. Le champ ne possède aucun contrôleur : l'éditeur en possède un,
//     afin que la valeur soit lue à l'enregistrement comme les autres champs.

import 'package:flutter/material.dart';

import 'package:snowbird_in_usa_tracker/logic/input_limits.dart';

class JourneyField extends StatefulWidget {
  final TextEditingController controller;
  final List<String> known;
  final String label;
  final String helper;

  const JourneyField({
    super.key,
    required this.controller,
    required this.known,
    required this.label,
    required this.helper,
  });

  @override
  State<JourneyField> createState() => _JourneyFieldState();
}

class _JourneyFieldState extends State<JourneyField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  // EN: Every known name containing what is typed, ignoring case; nothing to
  //     suggest when the field already holds exactly a known name.
  // FR: Chaque nom connu contenant ce qui est saisi, sans tenir compte de la
  //     casse ; rien à suggérer quand le champ contient déjà exactement un nom
  //     connu.
  Iterable<String> _options(TextEditingValue value) {
    final typed = value.text.trim().toLowerCase();
    if (widget.known.contains(value.text.trim())) return const [];
    return widget.known.where((n) => n.toLowerCase().contains(typed));
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.label, style: Theme.of(context).textTheme.bodyLarge),
            RawAutocomplete<String>(
              textEditingController: widget.controller,
              focusNode: _focus,
              optionsBuilder: _options,
              fieldViewBuilder: (context, controller, focus, onSubmitted) =>
                  TextFormField(
                controller: controller,
                focusNode: focus,
                maxLength: InputLimits.maxJourneyNameLength,
                textCapitalization: TextCapitalization.sentences,
                onFieldSubmitted: (_) => onSubmitted(),
                decoration: InputDecoration(
                  helperText: widget.helper,
                  helperMaxLines: 20,
                  counterText: '',
                ),
              ),
              optionsViewBuilder: (context, onSelected, options) => Align(
                alignment: AlignmentDirectional.topStart,
                child: Material(
                  elevation: 4,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 240),
                    child: ListView(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      children: [
                        for (final option in options)
                          ListTile(
                            title: Text(option),
                            onTap: () => onSelected(option),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}
