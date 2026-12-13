import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

import '../../domain/dto/entities/microphone_device_entity.dart';

class MicrophoneChannel {
  MicrophoneChannel(this._recorder);

  final AudioRecorder _recorder;

  StreamController<Uint8List>? _captureController;
  StreamSubscription<Uint8List>? _rawSubscription;
  int? _activeSampleRate;
  MicrophoneDeviceEntity? _selectedDevice;

  Stream<Uint8List>? getCurrentStream() => _captureController?.stream;

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<List<MicrophoneDeviceEntity>> listInputDevices() async {
    final devices = await _recorder.listInputDevices();

    return devices
        .map(
          (device) =>
              MicrophoneDeviceEntity(id: device.id, label: device.label),
        )
        .toList();
  }

  Future<void> selectDevice(MicrophoneDeviceEntity? device) async {
    _selectedDevice = device;

    if (_captureController != null) {
      await _rawSubscription?.cancel();
      await _recorder.stop();
      await _beginRecording();
    }
  }

  Future<Stream<Uint8List>> start({required int sampleRate}) async {
    await _rawSubscription?.cancel();
    await _captureController?.close();

    _activeSampleRate = sampleRate;
    _captureController = StreamController<Uint8List>.broadcast();

    await _beginRecording();

    return _captureController!.stream;
  }

  Future<void> _beginRecording() async {
    final controller = _captureController;
    final sampleRate = _activeSampleRate;
    final selectedDevice = _selectedDevice;

    if (controller == null || sampleRate == null) {
      return;
    }

    final stream = await _recorder.startStream(
      RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: 1,
        device: selectedDevice == null
            ? null
            : InputDevice(id: selectedDevice.id, label: selectedDevice.label),
      ),
    );

    _rawSubscription = stream.listen(
      controller.add,
      onError: controller.addError,
    );
  }

  Future<void> stop() async {
    await _rawSubscription?.cancel();
    _rawSubscription = null;

    await _recorder.stop();

    await _captureController?.close();
    _captureController = null;
    _activeSampleRate = null;
  }
}
