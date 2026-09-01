import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:data/data.dart' as data;
import 'package:violin_app/src/domain/dto/entities/detected_note_entity.dart';
import 'package:violin_app/src/external/services/pitch_class_mapper.dart';
import 'package:violin_app/src/external/services/pitch_detector.dart';

import '../../domain/dto/entities/detection_config_entity.dart';
import '../../domain/dto/entities/spectrum_analysis_entity.dart';
import '../provider/detection_config_provider.dart';
import 'microphone_datasource.dart';

/// Buffers decoded PCM16 samples across [AudioProcessingDatasource.feed]
/// calls until there is enough data to run an FFT window on.
class AudioSampleBuffer {
  late final List<data.Complex> values = [];
  late final spectrumController =
      StreamController<SpectrumAnalysisEntity>.broadcast();
}

class AudioProcessingDatasource {
  const AudioProcessingDatasource(
    this.detectionConfigProvider,
    this.buffer,
    this.pitchDetector,
    this.pitchClassMapper,
  );

  final DetectionConfigProvider detectionConfigProvider;
  final AudioSampleBuffer buffer;
  final PitchDetector pitchDetector;
  final PitchClassMapper pitchClassMapper;

  Stream<SpectrumAnalysisEntity> get spectrumStream =>
      buffer.spectrumController.stream;

  void feed(Uint8List rawData) {
    final bytes = ByteData.sublistView(rawData);

    for (var i = 0; i + 1 < bytes.lengthInBytes; i += 2) {
      buffer.values.add(data.Complex(bytes.getInt16(i, Endian.little), 0));
    }

    final config = detectionConfigProvider.get();
    final sampleSize = config.sampleSize;

    if (buffer.values.length < sampleSize) {
      return;
    }

    final window = buffer.values.take(sampleSize).toList();
    buffer.values.removeRange(0, sampleSize);

    final sampleRate = MicrophoneDatasource.sampleRate;

    final frequency = pitchDetector.detectFrequency(
      rawData,
      sampleRate,
      config,
    );

    final entity = SpectrumAnalysisEntity(
      hertzInterval: sampleRate / sampleSize,
      spectrum: window.hansTransformation().fftTransformation(
        sampleSize.toDouble(),
      ),
      notes: [if (frequency != null) pitchClassMapper.map(frequency)],
    );

    buffer.spectrumController.add(entity);
  }

  void reset() {
    buffer.values.clear();
  }

  Future<void> dispose() => buffer.spectrumController.close();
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
