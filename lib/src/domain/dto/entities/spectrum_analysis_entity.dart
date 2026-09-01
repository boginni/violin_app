import '../../../external/services/pitch_class_mapper.dart';

class SpectrumAnalysisEntity {
  const SpectrumAnalysisEntity({
    required this.hertzInterval,
    required this.spectrum,
    required this.notes,
  });

  final double hertzInterval;

  final List<double> spectrum;

  final List<MappedPitchEntity> notes;
}
