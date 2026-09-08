import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:violin_l10n/violin_l10n.dart';

import '../../../domain/dto/entities/mapped_pitch_entity.dart';
import '../../../domain/dto/entities/spectrum_analysis_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/widgets/shader_builder.dart';
import '../pitch_class_label.dart';

class SpectrumListeningComponent extends StatelessWidget {
  const SpectrumListeningComponent({
    super.key,
    required this.spectrum,
    required this.program,
    required this.onStop,
  });

  final SpectrumAnalysisEntity? spectrum;
  final FragmentProgram program;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final spectrum = this.spectrum;

    if (spectrum == null) {
      return Offstage();
    }

    final notes = spectrum.notes;
    final currentNote = notes.isEmpty ? null : notes.first;

    final pageWidth = MediaQuery.sizeOf(context).width;

    // return ExampleShaderDemo();

    return ShaderBuilder(
      shader: program.fragmentShader(),
      onBuild: (time, size, shader) {
        shader.setFloat(0, size.width);
        shader.setFloat(1, size.height);
        shader.setFloat(2, time.inMilliseconds / 1000);
      },
    );

    return ListView.builder(
      itemCount: spectrum.spectrum.length,
      itemBuilder: (context, index) {
        final hz = spectrum.hertzInterval * index;
        final value = spectrum.spectrum[index];

        final width = pageWidth * (value / 1000.0);

        return Row(
          mainAxisAlignment: .center,
          children: [
            Container(
              width: width.clamp(0, pageWidth),
              height: 1,
              color: Colors.red,
            ),
          ],
        );
      },
    );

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
                  : _NoteDetailsComponent(note: currentNote),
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

class _NoteDetailsComponent extends StatelessWidget {
  const _NoteDetailsComponent({required this.note});

  final MappedPitchEntity note;

  @override
  Widget build(BuildContext context) {
    final isInTune = note.centsOffset.abs() <= 5;

    final statusColor = isInTune ? Colors.green : context.colorScheme.error;

    final statusText = isInTune
        ? context.l10n.spectrum_in_tune
        : note.centsOffset < 0
        ? context.l10n.spectrum_too_flat
        : context.l10n.spectrum_too_sharp;

    return Column(
      mainAxisSize: .min,
      spacing: 12,
      children: [
        Text(
          '${note.pitchClass.label(context)}${note.octave}',
          style: context.textTheme.displayLarge,
        ),
        _CentsGaugeComponent(centsOffset: note.centsOffset, color: statusColor),
        Text(
          statusText,
          style: context.textTheme.titleMedium?.copyWith(color: statusColor),
        ),
      ],
    );
  }
}

class _CentsGaugeComponent extends StatelessWidget {
  const _CentsGaugeComponent({
    required this.centsOffset,
    required this.color,
  });

  final double centsOffset;
  final Color color;

  static const _maxCents = 50.0;

  @override
  Widget build(BuildContext context) {
    final fraction = centsOffset.clamp(-_maxCents, _maxCents) / _maxCents;

    return SizedBox(
      width: 220,
      height: 24,
      child: Stack(
        alignment: .center,
        children: [
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: context.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Container(width: 2, height: 24, color: context.colorScheme.outline),
          Align(
            alignment: Alignment(fraction, 0),
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(color: color, shape: .circle),
            ),
          ),
        ],
      ),
    );
  }
}
