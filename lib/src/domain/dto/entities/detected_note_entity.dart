import 'pitch_class.dart';
import 'violin_open_string.dart';

class DetectedNoteEntity {
  const DetectedNoteEntity({
    required this.pitchClass,
    required this.octave,
    required this.frequency,
    required this.expectedFrequency,
    required this.centsOffset,
    required this.closestOpenString,
  });

  final PitchClass pitchClass;

  final int octave;

  final double frequency;

  final double expectedFrequency;

  final double centsOffset;

  final ViolinOpenString? closestOpenString;

  bool get isInTune => centsOffset.abs() <= 5;
}
