import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/detected_note_entity.dart';
import '../dto/entities/detection_config_entity.dart';
import '../dto/entities/microphone_capture_entity.dart';

abstract interface class NoteDetectionRepository {
  Future<Result<List<DetectedNoteEntity>>> detect(
    MicrophoneCaptureEntity capture,
  );

  Future<Result<DetectionConfigEntity>> getDetectionConfig();

  Future<Result<void>> setDetectionConfig(DetectionConfigEntity config);
}
