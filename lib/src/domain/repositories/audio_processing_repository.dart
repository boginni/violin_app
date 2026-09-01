import 'dart:async';
import 'dart:typed_data';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/detection_config_entity.dart';
import '../dto/entities/spectrum_analysis_entity.dart';

abstract interface class AudioProcessingRepository {
  Future<Result<void>> feed(
    Uint8List rawData,
  );

  Stream<Result<SpectrumAnalysisEntity>> getSpectrumStream();

  Future<Result<DetectionConfigEntity>> getDetectionConfig();

  Future<Result<void>> setDetectionConfig(DetectionConfigEntity config);

  Future<Result<void>> startAudioProcessing();

  Future<Result<void>> stopAudioProcessing();
}
