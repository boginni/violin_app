import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/detection_config_entity.dart';
import '../../../domain/dto/entities/microphone_capture_entity.dart';
import '../../../domain/repositories/microphone_repository.dart';
import '../../../domain/repositories/note_detection_repository.dart';
import 'tuner_store.dart';

class TunerController {
  final MicrophoneRepository microphoneRepository;
  final AudioProcessingRepository noteDetectionRepository;
  final TunerStore store;

  TunerController(
    this.microphoneRepository,
    this.noteDetectionRepository, {
    required this.store,
  });

  Future<void> start() async {
    if (store.state is TunerStoreListeningState) {
      return;
    }

    store.state = TunerStoreState.listening(null, const []);

    final result = await microphoneRepository.startListening();

    if (result.isFailure) {
      store.state = TunerStoreState.failure(result.failure);

      if (result.failure.isFatal) {
        result.failure.throwError();
      }

      return;
    }

    await store.subscription?.cancel();
    store.subscription = result.success.listen(
      _onCapture,
      onError: (Object error, StackTrace stackTrace) {
        store.state = TunerStoreState.failure(
          UnknownFailure(error, stackTrace),
        );
      },
    );
  }

  Future<void> _onCapture(MicrophoneCaptureEntity capture) async {
    final result = await noteDetectionRepository.detect(capture);

    store.state = TunerStoreState.listening(
      capture,
      result.isSuccess ? result.success : const [],
    );
  }

  Future<void> stop() async {
    await store.subscription?.cancel();
    store.subscription = null;

    final result = await microphoneRepository.stopListening();

    store.state = TunerStoreState.idle();

    if (result.isFailure && result.failure.isFatal) {
      result.failure.throwError();
    }
  }

  void dispose() {
    unawaited(store.subscription?.cancel());
  }

  Future<Result<DetectionConfigEntity>> getDetectionConfig() =>
      noteDetectionRepository.getDetectionConfig();

  Future<Result<void>> setDetectionConfig(DetectionConfigEntity config) =>
      noteDetectionRepository.setDetectionConfig(config);
}
