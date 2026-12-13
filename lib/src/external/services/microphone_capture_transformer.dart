import 'dart:async';
import 'dart:typed_data';

import '../../domain/dto/entities/microphone_capture_entity.dart';

class MicrophoneCaptureTransformer
    extends StreamTransformerBase<Uint8List, MicrophoneCaptureEntity> {
  const MicrophoneCaptureTransformer({
    this.sampleRate = 44100,
    this.windowSizeInBytes = 8192,
  });

  final int sampleRate;
  final int windowSizeInBytes;

  @override
  Stream<MicrophoneCaptureEntity> bind(Stream<Uint8List> stream) async* {
    final buffer = <int>[];

    await for (final chunk in stream) {
      buffer.addAll(chunk);

      while (buffer.length >= windowSizeInBytes) {
        final window = Uint8List.fromList(
          buffer.sublist(0, windowSizeInBytes),
        );

        buffer.removeRange(0, windowSizeInBytes ~/ 2);

        yield MicrophoneCaptureEntity(
          samples: window,
          sampleRate: sampleRate,
        );
      }
    }
  }
}
