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

  @override
  SpectrumStoreState get value => _state;
}

sealed class SpectrumStoreState {
  const SpectrumStoreState();

  factory SpectrumStoreState.initial() = SpectrumStoreInitialState;

  factory SpectrumStoreState.loading() = SpectrumStoreLoadingState;

  factory SpectrumStoreState.failure(Failure failure) =
      SpectrumStoreFailureState;

  factory SpectrumStoreState.idle(FragmentProgram program) =
      SpectrumStoreIdleState;

  factory SpectrumStoreState.listening(
    FragmentProgram program, [
    SpectrumAnalysisEntity? spectrum,
  ]) = SpectrumStoreListeningState;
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

class SpectrumStoreIdleState extends SpectrumStoreState {
  const SpectrumStoreIdleState(this.program);

  final FragmentProgram program;
}

class SpectrumStoreListeningState extends SpectrumStoreState {
  const SpectrumStoreListeningState(this.program, [this.spectrum]);

  final FragmentProgram program;

  // Null until the first analysis window is full: no spectrum yet, same screen.
  final SpectrumAnalysisEntity? spectrum;
}
