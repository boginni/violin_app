class DetectionConfigEntity {
  const DetectionConfigEntity({
    this.minFrequency = 180,
    this.maxFrequency = 3500,
    this.silenceRmsThreshold = 0.02,
  });

  final double minFrequency;

  final double maxFrequency;

  final double silenceRmsThreshold;

  DetectionConfigEntity copyWith({
    double? minFrequency,
    double? maxFrequency,
    double? silenceRmsThreshold,
  }) => DetectionConfigEntity(
    minFrequency: minFrequency ?? this.minFrequency,
    maxFrequency: maxFrequency ?? this.maxFrequency,
    silenceRmsThreshold: silenceRmsThreshold ?? this.silenceRmsThreshold,
  );
}
