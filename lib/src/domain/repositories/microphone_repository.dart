import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/microphone_capture_entity.dart';
import '../dto/entities/microphone_device_entity.dart';

abstract interface class MicrophoneRepository {
  Future<Result<Stream<MicrophoneCaptureEntity>>> startListening();

  Future<Result<void>> stopListening();

  Future<Result<Stream<MicrophoneCaptureEntity>?>> getCurrentStream();

  Future<Result<List<MicrophoneDeviceEntity>>> getAvailableDevices();

  Future<Result<void>> selectDevice(MicrophoneDeviceEntity? device);
}
