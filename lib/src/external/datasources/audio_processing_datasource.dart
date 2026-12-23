import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:data/data.dart' as data;
import 'package:pitch_detection/pitch_detection.dart';

import '../../domain/dto/entities/spectrum_analysis_entity.dart';
import '../stores/detection_config_store.dart';
import '../stores/audio_sample_store.dart';
import 'microphone_datasource.dart';

class AudioProcessingDatasource {
  const AudioProcessingDatasource(
    this.detectionConfigStore,
    this.sampleStore,
    this.pitchDetector,
    this.pitchClassMapper,
  );

  final DetectionConfigStore detectionConfigStore;
  final AudioSampleStore sampleStore;
  final PitchDetector pitchDetector;
  final PitchClassFormat pitchClassMapper;

  Stream<SpectrumAnalysisEntity> get spectrumStream =>
      sampleStore.spectrumController.stream;

  void feed(Uint8List rawData) {
    final bytes = ByteData.sublistView(rawData);

    for (var i = 0; i + 1 < bytes.lengthInBytes; i += 2) {
      sampleStore.values.add(data.Complex(bytes.getInt16(i, Endian.little), 0));
    }

    final config = detectionConfigStore.config;
    final sampleSize = config.sampleSize;

    if (sampleStore.values.length < sampleSize) {
      return;
    }

    final window = sampleStore.values.take(sampleSize).toList();

    sampleStore.values.removeRange(0, sampleSize);

    final frequency = pitchDetector.detectFrequency(
      rawData,
      microphoneSampleRate,
      config.pitchDetection,
    );

    final entity = SpectrumAnalysisEntity(
      hertzInterval: microphoneSampleRate / sampleSize,
      spectrum: window.hansTransformation().fftTransformation(
        sampleSize.toDouble(),
      ),
      notes: [if (frequency != null) pitchClassMapper.map(frequency)],
    );

    sampleStore.spectrumController.add(entity);
  }

  void reset() {
    sampleStore.values.clear();
  }

  Future<void> dispose() => sampleStore.spectrumController.close();
}

extension on List<data.Complex> {
  List<data.Complex> hansTransformation() {
    return [
      for (var i = 0; i < length; i++)
        this[i] * (0.5 - 0.5 * cos(2 * pi * i / (length - 1))),
    ];
  }

  List<double> fftTransformation(
    double sampleSize,
  ) {
    return data
        .fft(this)
        .take(sampleSize ~/ 2 + 1)
        .map((value) => sqrt(pow(value.a, 2) + pow(value.b, 2)) / sampleSize)
        .toList();
  }
}
