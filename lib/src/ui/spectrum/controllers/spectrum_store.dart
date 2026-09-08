import 'dart:async';
import 'dart:ui';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/microphone_capture_entity.dart';
import '../../../domain/dto/entities/spectrum_analysis_entity.dart';

class SpectrumStore extends ChangeNotifier
    implements ValueListenable<SpectrumStoreState> {
  SpectrumStoreState _state = SpectrumStoreState.idle();
  SpectrumPageState _pageState = SpectrumPageState.initial();

  SpectrumStoreState get state => _state;

  set state(SpectrumStoreState value) {
    _state = value;
    notifyListeners();
  }

  SpectrumPageState get pageState => _pageState;

  set pageState(SpectrumPageState value) {
    _pageState = value;
    notifyListeners();
  }

  StreamSubscription<MicrophoneCaptureEntity>? subscription;

  @override
  SpectrumStoreState get value => _state;
}

sealed class SpectrumStoreState {
  const SpectrumStoreState();

  factory SpectrumStoreState.idle() = SpectrumStoreIdleState;

  factory SpectrumStoreState.listening([
    SpectrumAnalysisEntity? spectrum,
  ]) = SpectrumStoreListeningState;

  factory SpectrumStoreState.failure(Failure failure) =
      SpectrumStoreFailureState;
}

class SpectrumStoreIdleState extends SpectrumStoreState {
  const SpectrumStoreIdleState();
}

class SpectrumStoreListeningState extends SpectrumStoreState {
  const SpectrumStoreListeningState([this.spectrum]);

  final SpectrumAnalysisEntity? spectrum;
}

class SpectrumStoreFailureState extends SpectrumStoreState {
  const SpectrumStoreFailureState(this.failure);

  final Failure failure;
}

sealed class SpectrumPageState {
  const SpectrumPageState();

  factory SpectrumPageState.initial() = SpectrumPageInitialState;

  factory SpectrumPageState.loading() = SpectrumPageLoadingState;

  factory SpectrumPageState.success(FragmentProgram program) =
      SpectrumPageSuccessState;

  factory SpectrumPageState.failure(Failure failure) = SpectrumPageFailureState;

  factory SpectrumPageState.permissionFailure(Failure failure) =
      SpectrumPagePermissionFailureState;
}

class SpectrumPageInitialState extends SpectrumPageState {
  const SpectrumPageInitialState();
}

class SpectrumPageLoadingState extends SpectrumPageState {
  const SpectrumPageLoadingState();
}

class SpectrumPageSuccessState extends SpectrumPageState {
  const SpectrumPageSuccessState(this.program);

  final FragmentProgram program;
}

class SpectrumPageFailureState extends SpectrumPageState {
  const SpectrumPageFailureState(this.failure);

  final Failure failure;
}

class SpectrumPagePermissionFailureState extends SpectrumPageState {
  const SpectrumPagePermissionFailureState(this.failure);

  final Failure failure;
}
