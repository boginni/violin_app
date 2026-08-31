import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/detected_note_entity.dart';
import '../../domain/dto/entities/detection_config_entity.dart';
import '../../domain/dto/entities/microphone_capture_entity.dart';
import '../../domain/repositories/note_detection_repository.dart';
import '../provider/detection_config_provider.dart';
import '../services/pitch_class_mapper.dart';
import '../services/pitch_detector.dart';
import '../services/violin_open_string_locator.dart';

class Store {
  late List<data.Complex> values = [];
  late List<double> lastSpectrum = List.empty();
}

class AudioProcessingRepositoryImpl implements AudioProcessingRepository {
  final PitchDetector pitchDetector;
  final PitchClassMapper pitchClassMapper;
  final ViolinOpenStringLocator openStringLocator;
  final DetectionConfigProvider detectionConfigProvider;

  const AudioProcessingRepositoryImpl(
    this.pitchDetector,
    this.pitchClassMapper,
    this.openStringLocator,
    this.detectionConfigProvider,
  );

  @override
  Future<Result<List<DetectedNoteEntity>>> detect(
    MicrophoneCaptureEntity capture,
  ) async {
    try {
      final config = detectionConfigProvider.get();
      final frequency = pitchDetector.detectFrequency(
        capture.samples,
        capture.sampleRate,
        config,
      );

      if (frequency == null) {
        return const Result.success([]);
      }

      final pitch = pitchClassMapper.map(frequency);

      return Result.success([
        DetectedNoteEntity(
          pitchClass: pitch.pitchClass,
          octave: pitch.octave,
          frequency: frequency,
          expectedFrequency: pitch.expectedFrequency,
          centsOffset: pitch.centsOffset,
          closestOpenString: openStringLocator.locate(frequency),
        ),
      ]);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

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
}
