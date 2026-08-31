import 'dart:math';
import 'dart:typed_data';

import 'package:data/data.dart' as data;
import 'package:flutter/material.dart';
import 'package:violin_l10n/violin_l10n.dart';

import '../../../domain/dto/entities/detected_note_entity.dart';
import '../../../domain/dto/entities/microphone_capture_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../pitch_class_label.dart';

class Store {
  late List<data.Complex> values = [];
  late List<double> lastSpectrum = List.empty();
}

final store = Store();

class TunerListeningComponent extends StatelessWidget {
  const TunerListeningComponent({
    super.key,
    required this.capture,
    required this.notes,
    required this.onStop,
  });

  final MicrophoneCaptureEntity? capture;

  final List<DetectedNoteEntity> notes;

  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final currentNote = notes.isEmpty ? null : notes.first;

    final capture = this.capture;

    if (capture == null) {
      return Offstage();
    }

    final bytes = ByteData.sublistView(capture.samples);

    final decodedValues = [
      for (int i = 0; i < bytes.lengthInBytes; i += 2)
        data.Complex(bytes.getInt16(i, Endian.little), 0),
    ];

    store.values.addAll(decodedValues);

    final values = store.values;

    final sampleLength = 4096;

    if (values.length >= sampleLength) {
      final take = values.take(sampleLength).toList();
      store.values = values.sublist(sampleLength);

      // Hann window: taper the block's edges towards zero so the FFT sees
      // something closer to a periodic signal instead of an abrupt cutoff.
      final windowed = [
        for (int i = 0; i < take.length; i++)
          take[i] * (0.5 - 0.5 * cos(2 * pi * i / (take.length - 1))),
      ];

      store.lastSpectrum = data
          .fft(windowed)
          .take(sampleLength ~/ 2 + 1)
          .map(
            (e) => sqrt(pow(e.a, 2) + pow(e.b, 2)) / sampleLength,
          )
          .toList();
    }

    final relation = (capture.sampleRate / sampleLength);

    // final maxValue = store.lastSpectrum.fold(
    //   1.0,
    //   (previousValue, element) =>
    //       previousValue > element ? previousValue : element,
    // );
    // final

    final pageWidth = MediaQuery.sizeOf(context).width;

    return ListView.builder(
      itemCount: store.lastSpectrum.length,
      itemBuilder: (context, index) {
        final hz = relation * index;
        final value = store.lastSpectrum[index];

        final width = pageWidth * (value / 1000.0);

        return Row(
          mainAxisAlignment: .center,
          children: [
            Container(
              width: width.clamp(0, pageWidth),
              height: 2,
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
                      context.l10n.tuner_listening_hint,
                      style: context.textTheme.titleMedium,
                      textAlign: .center,
                    )
                  : _NoteDetailsComponent(note: currentNote),
            ),
          ),

          OutlinedButton.icon(
            onPressed: onStop,
            icon: const Icon(Icons.stop),
            label: Text(context.l10n.tuner_stop_listening),
          ),
        ],
      ),
    );
  }
}

class _NoteDetailsComponent extends StatelessWidget {
  const _NoteDetailsComponent({required this.note});

  final DetectedNoteEntity note;

  @override
  Widget build(BuildContext context) {
    final statusColor = note.isInTune
        ? Colors.green
        : context.colorScheme.error;

    final statusText = note.isInTune
        ? context.l10n.tuner_in_tune
        : note.centsOffset < 0
        ? context.l10n.tuner_too_flat
        : context.l10n.tuner_too_sharp;

    return Column(
      mainAxisSize: .min,
      spacing: 12,
      children: [
        Text(
          '${note.pitchClass.label(context)}${note.octave}',
          style: context.textTheme.displayLarge,
        ),
        Text(
          context.l10n.tuner_frequency_hz(note.frequency.toStringAsFixed(1)),
          style: context.textTheme.bodyLarge,
        ),
        _CentsGaugeComponent(centsOffset: note.centsOffset, color: statusColor),
        Text(
          statusText,
          style: context.textTheme.titleMedium?.copyWith(color: statusColor),
        ),
        if (note.closestOpenString case final closestOpenString?)
          Text(
            context.l10n.tuner_closest_string(closestOpenString.label(context)),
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
