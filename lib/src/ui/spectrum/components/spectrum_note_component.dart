import 'package:flutter/material.dart';
import 'package:violin_l10n/violin_l10n.dart';
import '../../../domain/dto/entities/spectrum_analysis_entity.dart';
import '../../app/extensions/context_extensions.dart';
import 'note_details_component.dart';

class SpectrumNoteComponent extends StatelessWidget {
  const SpectrumNoteComponent({
    super.key,
    required this.spectrum,
    required this.onStop,
  });

  final SpectrumAnalysisEntity spectrum;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final currentNote = spectrum.notes.firstOrNull;

    return Padding(
      padding: const .all(24),
      child: Column(
        spacing: 24,
        children: [
          Expanded(
            child: Center(
              child: currentNote == null
                  ? Text(
                      context.l10n.spectrum_listening_hint,
                      style: context.textTheme.titleMedium,
                      textAlign: .center,
                    )
                  : NoteDetailsComponent(note: currentNote),
            ),
          ),

          OutlinedButton.icon(
            onPressed: onStop,
            icon: const Icon(Icons.stop),
            label: Text(context.l10n.spectrum_stop_listening),
          ),
        ],
      ),
    );
  }
}
