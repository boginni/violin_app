import 'dart:typed_data';

class MicrophoneCaptureEntity {
  const MicrophoneCaptureEntity({
    required this.samples,
    required this.sampleRate,
  });

  final Uint8List samples;

  final int sampleRate;
}
