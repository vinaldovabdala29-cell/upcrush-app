import 'package:flutter/material.dart';

import '../services/tones/reply_gen_z_prompt.dart';
import '../theme/app_localizations.dart';

class ReplyMissionSelector extends StatelessWidget {
  const ReplyMissionSelector({
    super.key,
    required this.language,
    required this.selected,
    this.onSelected,
  });

  final AppLocalizations language;
  final ReplyMission selected;
  final ValueChanged<ReplyMission>? onSelected;

  String _label(ReplyMission mission) => switch (mission) {
        ReplyMission.flertar => language.ui(const {
            'pt': 'Flertar', 'en': 'Flirt', 'de': 'Flirten', 'es': 'Coquetear',
            'fr': 'Flirter', 'it': 'Flirtare', 'tr': 'Flört et',
            'pl': 'Flirtuj', 'ru': 'Флирт', 'ar': 'غازل',
          }),
        ReplyMission.paquerar => language.ui(const {
            'pt': 'Paquerar', 'en': 'Romantic', 'de': 'Romantisch',
            'es': 'Romántico', 'fr': 'Romantique', 'it': 'Romantico',
            'tr': 'Romantik', 'pl': 'Romantycznie', 'ru': 'Романтика',
            'ar': 'بأسلوب رومانسي',
          }),
      };

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: [
        for (final mission in ReplyMission.values)
          ChoiceChip(
            label: Text(_label(mission)),
            selected: mission == selected,
            onSelected: onSelected == null
                ? null
                : (active) {
                    if (active) onSelected!(mission);
                  },
          ),
      ],
    );
  }
}
