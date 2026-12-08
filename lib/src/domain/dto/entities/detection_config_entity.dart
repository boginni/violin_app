import 'package:pitch_detection/pitch_detection.dart';

class DetectionConfigEntity {
  const DetectionConfigEntity({
    this.pitchDetection = const PitchDetectionConfigEntity(),
    this.sampleSize = 4096,
    this.maxMagnitude,
  });

  final PitchDetectionConfigEntity pitchDetection;

  final int sampleSize;

  final double? maxMagnitude;

  DetectionConfigEntity copyWith({
    PitchDetectionConfigEntity? pitchDetection,
    int? sampleSize,
    double? maxMagnitude,
  }) => DetectionConfigEntity(
    pitchDetection: pitchDetection ?? this.pitchDetection,
    sampleSize: sampleSize ?? this.sampleSize,
    maxMagnitude: maxMagnitude ?? this.maxMagnitude,
  );
}
