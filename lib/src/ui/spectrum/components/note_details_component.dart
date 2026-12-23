import 'package:flutter/material.dart';
import 'package:pitch_detection/pitch_detection.dart';
import 'package:violin_l10n/violin_l10n.dart';

import '../../app/extensions/context_extensions.dart';
import '../pitch_class_label.dart';
import 'cents_gauge_component.dart';

class NoteDetailsComponent extends StatelessWidget {
  const NoteDetailsComponent({super.key, required this.note});

  final MappedPitchEntity note;

  @override
  Widget build(BuildContext context) {
    final isInTune = note.centsOffset.abs() <= 5;

    final statusColor = isInTune ? Colors.green : context.colorScheme.error;

    final offTuneText = note.centsOffset < 0
        ? context.l10n.spectrum_too_flat
        : context.l10n.spectrum_too_sharp;

    final statusText = isInTune ? context.l10n.spectrum_in_tune : offTuneText;

    return Column(
      mainAxisSize: .min,
      spacing: 12,
      children: [
        Text(
          '${note.pitchClass.label(context)}${note.octave}',
          style: context.textTheme.displayLarge,
        ),
        CentsGaugeComponent(centsOffset: note.centsOffset, color: statusColor),
        Text(
          statusText,
          style: context.textTheme.titleMedium?.copyWith(color: statusColor),
        ),
      ],
    );
  }
}
