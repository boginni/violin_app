class DetectionConfigEntity {
  const DetectionConfigEntity({
    this.minFrequency = 100,
    this.maxFrequency = 3500,
    this.silenceRmsThreshold = 0.02,
    this.sampleSize = 4096,
    this.maxMagnitude,
  });

  final double minFrequency;

  final double maxFrequency;

  final double silenceRmsThreshold;

  final int sampleSize;

  final double? maxMagnitude;

  DetectionConfigEntity copyWith({
    double? minFrequency,
    double? maxFrequency,
    double? silenceRmsThreshold,
    int? sampleSize,
    double? maxMagnitude,
  }) => DetectionConfigEntity(
    minFrequency: minFrequency ?? this.minFrequency,
    maxFrequency: maxFrequency ?? this.maxFrequency,
    silenceRmsThreshold: silenceRmsThreshold ?? this.silenceRmsThreshold,
    sampleSize: sampleSize ?? this.sampleSize,
    maxMagnitude: maxMagnitude ?? this.maxMagnitude,
  );
}
