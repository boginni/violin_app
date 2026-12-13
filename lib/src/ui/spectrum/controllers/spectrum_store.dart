import 'dart:async';
import 'dart:ui';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/microphone_capture_entity.dart';
import '../../../domain/dto/entities/spectrum_analysis_entity.dart';

class SpectrumStore extends ChangeNotifier
    implements ValueListenable<SpectrumStoreState> {
  SpectrumStoreState _state = SpectrumStoreState.initial();

  SpectrumStoreState get state => _state;

  set state(SpectrumStoreState value) {
    _state = value;
    notifyListeners();
  }

  StreamSubscription<MicrophoneCaptureEntity>? subscription;
  StreamSubscription<Result<SpectrumAnalysisEntity>>? spectrumSubscription;

  bool get isListening {
    final state = _state;

    return state is SpectrumStoreSuccessState && state.isListening;
  }

  @override
  SpectrumStoreState get value => _state;
}

sealed class SpectrumStoreState {
  const SpectrumStoreState();

  factory SpectrumStoreState.initial() = SpectrumStoreInitialState;

  factory SpectrumStoreState.loading() = SpectrumStoreLoadingState;

  factory SpectrumStoreState.failure(Failure failure) =
      SpectrumStoreFailureState;

  factory SpectrumStoreState.success(
    FragmentProgram program, {
    bool isListening,
    SpectrumAnalysisEntity? spectrum,
  }) = SpectrumStoreSuccessState;
}

class SpectrumStoreInitialState extends SpectrumStoreState {
  const SpectrumStoreInitialState();
}

class SpectrumStoreLoadingState extends SpectrumStoreState {
  const SpectrumStoreLoadingState();
}

class SpectrumStoreFailureState extends SpectrumStoreState {
  const SpectrumStoreFailureState(this.failure);

  final Failure failure;
}

class SpectrumStoreSuccessState extends SpectrumStoreState {
  const SpectrumStoreSuccessState(
    this.program, {
    this.isListening = false,
    this.spectrum,
  });

  final FragmentProgram program;

  final bool isListening;

  /// Null until the first analysis window is full: no spectrum yet, same screen.
  final SpectrumAnalysisEntity? spectrum;
}
