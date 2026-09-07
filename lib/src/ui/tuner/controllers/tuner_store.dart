import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/microphone_capture_entity.dart';
import '../../../domain/dto/entities/spectrum_analysis_entity.dart';

class TunerStore extends ChangeNotifier
    implements ValueListenable<TunerStoreState> {
  TunerStoreState _state = TunerStoreState.idle();

  TunerStoreState get state => _state;

  StreamSubscription<MicrophoneCaptureEntity>? subscription;

  set state(TunerStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  TunerStoreState get value => _state;
}

sealed class TunerStoreState {
  const TunerStoreState();

  factory TunerStoreState.idle() = TunerStoreIdleState;

  factory TunerStoreState.listening([
    SpectrumAnalysisEntity? spectrum,
  ]) = TunerStoreListeningState;

  factory TunerStoreState.failure(Failure failure) = TunerStoreFailureState;
}

class TunerStoreIdleState extends TunerStoreState {
  const TunerStoreIdleState();
}

class TunerStoreListeningState extends TunerStoreState {
  const TunerStoreListeningState([this.spectrum]);

  final SpectrumAnalysisEntity? spectrum;
}

class TunerStoreFailureState extends TunerStoreState {
  const TunerStoreFailureState(this.failure);

  final Failure failure;
}
