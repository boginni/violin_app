import 'package:pitch_detection/pitch_detection.dart';

enum ViolinOpenStringEnum {
  g3(pitchClass: PitchClassEnum.g, octave: 3, frequency: 196.00),
  d4(pitchClass: PitchClassEnum.d, octave: 4, frequency: 293.66),
  a4(pitchClass: PitchClassEnum.a, octave: 4, frequency: 440.00),
  e5(pitchClass: PitchClassEnum.e, octave: 5, frequency: 659.25);

  const ViolinOpenStringEnum({
    required this.pitchClass,
    required this.octave,
    required this.frequency,
  });

  final PitchClassEnum pitchClass;

  final int octave;

  final double frequency;
}
