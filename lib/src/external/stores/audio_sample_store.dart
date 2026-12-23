import 'dart:async';
import 'package:data/data.dart' as data;

import '../../domain/dto/entities/spectrum_analysis_entity.dart';

/// The decoded samples kept until [DetectionConfigEntity.sampleSize] fills a window.
class AudioSampleStore {
  late final List<data.Complex> values = [];
  late final spectrumController =
      StreamController<SpectrumAnalysisEntity>.broadcast();
}
