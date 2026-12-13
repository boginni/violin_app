import 'dart:async';
import 'package:data/data.dart' as data;

import '../../domain/dto/entities/spectrum_analysis_entity.dart';

/// Buffers decoded PCM16 samples across the chunks fed to the analysis until there is enough data to run an FFT window on.
class AudioSampleStore {
  late final List<data.Complex> values = [];
  late final spectrumController =
      StreamController<SpectrumAnalysisEntity>.broadcast();
}
