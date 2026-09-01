import 'detected_note_entity.dart';

class SpectrumAnalysisEntity {
  const SpectrumAnalysisEntity({
    required this.hertzInterval,
    required this.spectrum,
    required this.notes,
  });

  final double hertzInterval;

  final List<double> spectrum;

  final List<DetectedNoteEntity> notes;
}
