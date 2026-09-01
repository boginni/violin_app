import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/detection_config_entity.dart';
import '../../../domain/dto/entities/microphone_capture_entity.dart';
import '../../../domain/dto/entities/spectrum_analysis_entity.dart';
import '../../../domain/repositories/audio_processing_repository.dart';
import '../../../domain/repositories/microphone_repository.dart';
import 'tuner_store.dart';

class TunerController {
  final MicrophoneRepository microphoneRepository;
  final AudioProcessingRepository audioProcessingRepository;
  final TunerStore store;

  TunerController(
    this.microphoneRepository,
    this.audioProcessingRepository, {
    required this.store,
  });

  StreamSubscription<Result<SpectrumAnalysisEntity>>? _spectrumSubscription;

  Future<void> start() async {
    if (store.state is TunerStoreListeningState) {
      return;
    }

    store.state = TunerStoreState.listening(null, const []);

    final processingResult = await audioProcessingRepository
        .startAudioProcessing();

    if (processingResult.isFailure) {
      store.state = TunerStoreState.failure(processingResult.failure);

      if (processingResult.failure.isFatal) {
        processingResult.failure.throwError();
      }

      return;
    }

    final result = await microphoneRepository.startListening();

    if (result.isFailure) {
      store.state = TunerStoreState.failure(result.failure);

      if (result.failure.isFatal) {
        result.failure.throwError();
      }

      return;
    }

    await _spectrumSubscription?.cancel();
    _spectrumSubscription = audioProcessingRepository.getSpectrumStream().listen(
      _onSpectrum,
    );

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
    final feedResult = await audioProcessingRepository.feed(capture.samples);

    if (feedResult.isFailure) {
      store.state = TunerStoreState.failure(feedResult.failure);

      if (feedResult.failure.isFatal) {
        feedResult.failure.throwError();
      }

      return;
    }

    final currentState = store.state;

    store.state = TunerStoreState.listening(
      capture,
      currentState is TunerStoreListeningState ? currentState.notes : const [],
      currentState is TunerStoreListeningState ? currentState.spectrum : null,
    );
  }

  void _onSpectrum(Result<SpectrumAnalysisEntity> result) {
    if (result.isFailure) {
      return;
    }

    final currentState = store.state;

    store.state = TunerStoreState.listening(
      currentState is TunerStoreListeningState ? currentState.capture : null,
      result.success.notes,
      result.success,
    );
  }

  Future<void> stop() async {
    await store.subscription?.cancel();
    store.subscription = null;

    await _spectrumSubscription?.cancel();
    _spectrumSubscription = null;

    final captureResult = await microphoneRepository.stopListening();
    final processingResult = await audioProcessingRepository
        .stopAudioProcessing();

    store.state = TunerStoreState.idle();

    final failure = captureResult.isFailure
        ? captureResult.failure
        : processingResult.isFailure
        ? processingResult.failure
        : null;

    if (failure != null && failure.isFatal) {
      failure.throwError();
    }
  }

  void dispose() {
    unawaited(store.subscription?.cancel());
    unawaited(_spectrumSubscription?.cancel());
  }

  Future<Result<DetectionConfigEntity>> getDetectionConfig() =>
      audioProcessingRepository.getDetectionConfig();

  Future<Result<void>> setDetectionConfig(DetectionConfigEntity config) =>
      audioProcessingRepository.setDetectionConfig(config);
}
