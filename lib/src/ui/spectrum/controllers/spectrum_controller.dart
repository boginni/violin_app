import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:violin_shaders/violin_shaders.dart';

import '../../../domain/dto/entities/detection_config_entity.dart';
import '../../../domain/dto/entities/microphone_capture_entity.dart';
import '../../../domain/dto/entities/spectrum_analysis_entity.dart';
import '../../../domain/repositories/audio_processing_repository.dart';
import '../../../domain/repositories/microphone_repository.dart';
import '../../../domain/repositories/shader_repository.dart';
import 'spectrum_store.dart';

class SpectrumController {
  final MicrophoneRepository microphoneRepository;
  final AudioProcessingRepository audioProcessingRepository;
  final ShaderRepository shaderRepository;
  final SpectrumStore store;

  const SpectrumController(
    this.microphoneRepository,
    this.audioProcessingRepository,
    this.shaderRepository, {
    required this.store,
  });

  Future<void> init() async {
    if (store.isListening || store.subscription != null) {
      await stop();
    }

    store.state = SpectrumStoreState.loading();

    await Future.delayed(Duration(seconds: 1));

    final result = await shaderRepository.getFromPath(
      ViolinShadersShaders.waveFrag,
    );

    if (result.isFailure) {
      store.state = SpectrumStoreState.failure(result.failure);
      return;
    }

    store.state = SpectrumStoreState.success(result.success);
  }

  Future<void> start() async {
    final state = store.state;

    if (state is! SpectrumStoreSuccessState || state.isListening) {
      return;
    }

    store.state = SpectrumStoreState.success(
      state.program,
      isListening: true,
    );

    final processingResult = await audioProcessingRepository
        .startAudioProcessing();

    if (processingResult.isFailure) {
      store.state = SpectrumStoreState.failure(processingResult.failure);

      if (processingResult.failure.isFatal) {
        processingResult.failure.throwError();
      }

      return;
    }

    final result = await microphoneRepository.startListening();

    if (result.isFailure) {
      store.state = SpectrumStoreState.failure(result.failure);

      if (result.failure.isFatal) {
        result.failure.throwError();
      }

      return;
    }

    await store.spectrumSubscription?.cancel();
    store.spectrumSubscription = audioProcessingRepository
        .getSpectrumStream()
        .listen(
          _onSpectrum,
        );

    await store.subscription?.cancel();
    store.subscription = result.success.listen(
      _onCapture,
      onError: (Object error, StackTrace stackTrace) {
        store.state = SpectrumStoreState.failure(
          UnknownFailure(error, stackTrace),
        );
      },
    );
  }

  Future<void> _onCapture(MicrophoneCaptureEntity capture) async {
    final feedResult = await audioProcessingRepository.feed(capture.samples);

    if (feedResult.isFailure) {
      store.state = SpectrumStoreState.failure(feedResult.failure);

      if (feedResult.failure.isFatal) {
        feedResult.failure.throwError();
      }
    }
  }

  void _onSpectrum(Result<SpectrumAnalysisEntity> result) {
    final state = store.state;

    final isListening = state is SpectrumStoreSuccessState && state.isListening;

    if (result.isSuccess && isListening) {
      store.state = SpectrumStoreState.success(
        state.program,
        isListening: true,
        spectrum: result.success,
      );
    }
  }

  Future<void> stop() async {
    final state = store.state;

    await store.subscription?.cancel();
    store.subscription = null;

    await store.spectrumSubscription?.cancel();
    store.spectrumSubscription = null;

    final captureResult = await microphoneRepository.stopListening();
    final processingResult = await audioProcessingRepository
        .stopAudioProcessing();

    if (state is SpectrumStoreSuccessState && state.isListening) {
      store.state = SpectrumStoreState.success(state.program);
    }

    final processingFailure = processingResult.isFailure
        ? processingResult.failure
        : null;

    final stopFailure = captureResult.isFailure
        ? captureResult.failure
        : processingFailure;

    if (stopFailure != null && stopFailure.isFatal) {
      stopFailure.throwError();
    }
  }

  void dispose() {
    unawaited(store.subscription?.cancel());
    unawaited(store.spectrumSubscription?.cancel());
  }

  Future<Result<DetectionConfigEntity>> getDetectionConfig() =>
      audioProcessingRepository.getDetectionConfig();

  Future<Result<void>> setDetectionConfig(DetectionConfigEntity config) =>
      audioProcessingRepository.setDetectionConfig(config);
}
