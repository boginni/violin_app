import 'dart:typed_data';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/detection_config_entity.dart';
import '../../domain/dto/entities/spectrum_analysis_entity.dart';
import '../../domain/repositories/audio_processing_repository.dart';
import '../datasources/audio_processing_datasource.dart';
import '../provider/detection_config_provider.dart';

class AudioProcessingRepositoryImpl implements AudioProcessingRepository {
  final AudioProcessingDatasource datasource;
  final DetectionConfigProvider detectionConfigProvider;

  const AudioProcessingRepositoryImpl(
    this.datasource,
    this.detectionConfigProvider,
  );

  @override
  Future<Result<void>> feed(Uint8List rawData) async {
    try {
      datasource.feed(rawData);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Stream<Result<SpectrumAnalysisEntity>> getSpectrumStream() =>
      datasource.spectrumStream.map(Result.success);

  @override
  Future<Result<DetectionConfigEntity>> getDetectionConfig() async {
    try {
      return Result.success(detectionConfigProvider.get());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> setDetectionConfig(DetectionConfigEntity config) async {
    try {
      detectionConfigProvider.set(config);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> startAudioProcessing() async {
    try {
      datasource.reset();

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> stopAudioProcessing() async {
    try {
      datasource.reset();

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
