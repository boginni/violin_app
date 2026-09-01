import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:data/data.dart' as data;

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
    this._detectionConfigProvider,
    this._buffer,
  );

  final DetectionConfigProvider _detectionConfigProvider;
  final AudioSampleBuffer _buffer;

  Stream<SpectrumAnalysisEntity> get spectrumStream =>
      _buffer.spectrumController.stream;

  void feed(Uint8List rawData) {
    final bytes = ByteData.sublistView(rawData);

    for (var i = 0; i + 1 < bytes.lengthInBytes; i += 2) {
      _buffer.values.add(data.Complex(bytes.getInt16(i, Endian.little), 0));
    }

    final config = _detectionConfigProvider.get();
    final sampleSize = config.sampleSize;

    if (_buffer.values.length < sampleSize) {
      return;
    }

    final window = _buffer.values.take(sampleSize).toList();
    _buffer.values.removeRange(0, sampleSize);

    _buffer.spectrumController.add(_analyze(window, sampleSize, config));
  }

  SpectrumAnalysisEntity _analyze(
    List<data.Complex> window,
    int sampleSize,
    DetectionConfigEntity config,
  ) {
    // Hann window: taper the block's edges towards zero so the FFT sees
    // something closer to a periodic signal instead of an abrupt cutoff.
    final windowed = [
      for (var i = 0; i < window.length; i++)
        window[i] * (0.5 - 0.5 * cos(2 * pi * i / (window.length - 1))),
    ];

    final maxMagnitude = config.maxMagnitude;

    final spectrum = data
        .fft(windowed)
        .take(sampleSize ~/ 2 + 1) // drop the mirrored half
        .map((value) {
          final magnitude =
              sqrt(pow(value.a, 2) + pow(value.b, 2)) / sampleSize;

          return maxMagnitude == null ? magnitude : magnitude / maxMagnitude;
        })
        .toList();

    return SpectrumAnalysisEntity(
      hertzInterval: MicrophoneDatasource.sampleRate / sampleSize,
      spectrum: spectrum,
      notes: const [],
    );
  }

  void reset() {
    _buffer.values.clear();
  }

  Future<void> dispose() => _buffer.spectrumController.close();
}
