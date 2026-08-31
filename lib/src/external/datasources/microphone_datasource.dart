import 'dart:typed_data';

import 'package:record/record.dart';
import 'package:violin_app/src/domain/dto/entities/microphone_capture_entity.dart';

import '../../domain/dto/entities/microphone_device_entity.dart';
import '../architecture/microphone_failures.dart';
import 'microphone_recorder.dart';

class MicrophoneDatasource {
  const MicrophoneDatasource(this._recorder);

  final MicrophoneRecorder _recorder;

  static const int sampleRate = 44100;

  Future<Stream<MicrophoneCaptureEntity>> startStream() async {
    final hasPermission = await _recorder.hasPermission();

    if (!hasPermission) {
      throw MicrophonePermissionDeniedFailure(StackTrace.current);
    }

    final stream = await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: 1,
      ),
    );

    return stream.map(
      (event) => MicrophoneCaptureEntity(
        samples: event,
        sampleRate: sampleRate,
      ),
    );
  }

  Future<void> stopStream() async {
    await _recorder.stop();
  }

  Stream<MicrophoneCaptureEntity>? getCurrentStream() =>
      _recorder.getCurrentStream()?.map(
        (event) => MicrophoneCaptureEntity(
          samples: event,
          sampleRate: sampleRate,
        ),
      );

  Future<List<MicrophoneDeviceEntity>> listAvailableDevices() async {
    final devices = await _recorder.listInputDevices();

    return devices
        .map(
          (device) =>
              MicrophoneDeviceEntity(id: device.id, label: device.label),
        )
        .toList();
  }

  Future<void> selectDevice(MicrophoneDeviceEntity? device) async {
    await _recorder.selectDevice(
      device,
    );
  }
}
