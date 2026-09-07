import 'pitch_class.dart';

class MappedPitchEntity {
  const MappedPitchEntity({
    required this.pitchClass,
    required this.octave,
    required this.expectedFrequency,
    required this.centsOffset,
  });

  final PitchClass pitchClass;

  final int octave;

  final double expectedFrequency;

  final double centsOffset;
}
