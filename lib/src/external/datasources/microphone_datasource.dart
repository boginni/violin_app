import '../../domain/dto/entities/microphone_capture_entity.dart';
import '../../domain/dto/entities/microphone_device_entity.dart';
import '../architecture/microphone_failures.dart';
import '../wrapper/microphone_channel.dart';

const microphoneSampleRate = 44100;

class MicrophoneDatasource {
  const MicrophoneDatasource(this._microphoneChannel);

  final MicrophoneChannel _microphoneChannel;

  Future<Stream<MicrophoneCaptureEntity>> startStream() async {
    final hasPermission = await _microphoneChannel.hasPermission();

    if (hasPermission == false) {
      throw MicrophonePermissionDeniedFailure(StackTrace.current);
    }

    final stream = await _microphoneChannel.start(
      sampleRate: microphoneSampleRate,
    );

    return stream.map(
      (event) => MicrophoneCaptureEntity(
        samples: event,
        sampleRate: microphoneSampleRate,
      ),
    );
  }

  Future<void> stopStream() async {
    await _microphoneChannel.stop();
  }

  Stream<MicrophoneCaptureEntity>? getCurrentStream() =>
      _microphoneChannel.getCurrentStream()?.map(
        (event) => MicrophoneCaptureEntity(
          samples: event,
          sampleRate: microphoneSampleRate,
        ),
      );

  Future<List<MicrophoneDeviceEntity>> listAvailableDevices() async {
    final devices = await _microphoneChannel.listInputDevices();

    return devices
        .map(
          (device) =>
              MicrophoneDeviceEntity(id: device.id, label: device.label),
        )
        .toList();
  }

  Future<void> selectDevice(MicrophoneDeviceEntity? device) async {
    await _microphoneChannel.selectDevice(
      device,
    );
  }
}
