import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/microphone_capture_entity.dart';
import '../../domain/dto/entities/microphone_device_entity.dart';
import '../../domain/repositories/microphone_repository.dart';
import '../datasources/microphone_datasource.dart';
import '../services/microphone_capture_transformer.dart';

class MicrophoneRepositoryImpl implements MicrophoneRepository {
  final MicrophoneDatasource datasource;
  final MicrophoneCaptureTransformer captureTransformer;

  const MicrophoneRepositoryImpl(this.datasource, this.captureTransformer);

  @override
  Future<Result<Stream<MicrophoneCaptureEntity>>> startListening() async {
    try {
      final pcmStream = await datasource.startStream();

      return Result.success(pcmStream);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> stopListening() async {
    try {
      await datasource.stopStream();

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<Stream<MicrophoneCaptureEntity>?>> getCurrentStream() async {
    try {
      final pcmStream = datasource.getCurrentStream();

      if (pcmStream == null) {
        return const Result.success();
      }

      return Result.success(pcmStream);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<MicrophoneDeviceEntity>>> getAvailableDevices() async {
    try {
      return Result.success(await datasource.listAvailableDevices());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> selectDevice(MicrophoneDeviceEntity? device) async {
    try {
      await datasource.selectDevice(device);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
