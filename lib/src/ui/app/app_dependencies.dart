import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:pitch_detection/pitch_detection.dart';
import 'package:record/record.dart';

import '../../domain/environment_settings.dart';
import '../../domain/repositories/audio_processing_repository.dart';
import '../../domain/repositories/device_runtime_repository.dart';
import '../../domain/repositories/microphone_repository.dart';
import '../../domain/repositories/shader_repository.dart';
import '../../domain/repositories/shorten_url_repository.dart';
import '../../external/datasources/audio_processing_datasource.dart';
import '../../external/datasources/device_runtime_datasource.dart';
import '../../external/datasources/microphone_datasource.dart';
import '../../external/datasources/shader_datasource.dart';
import '../../external/wrapper/microphone_channel.dart';
import '../../external/datasources/shorten_url_datasource.dart';
import '../../external/interceptors/dio_failure_handling_interceptor.dart';
import '../../external/stores/detection_config_store.dart';
import '../../external/stores/shorten_url_history_store.dart';
import '../../external/repositories/audio_processing_repository_impl.dart';
import '../../external/repositories/device_runtime_repository_impl.dart';
import '../../external/repositories/microphone_repository_impl.dart';
import '../../external/repositories/shader_repository_impl.dart';
import '../../external/repositories/shorten_url_repository_impl.dart';
import '../../external/services/microphone_capture_transformer.dart';
import '../../external/services/violin_open_string_locator.dart';
import '../../external/stores/audio_sample_store.dart';
import 'controllers/app_store.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  static void init() {
    _registerAll(_app);
  }

  static void _registerAll(GetIt i) {
    const environment = EnvironmentSettings();

    i.registerSingleton(environment);

    final dio = Dio();

    dio.interceptors.add(DioFailureHandlingInterceptor(environment));

    i.registerSingleton(dio);
    i.registerSingleton(AppStore());

    i.registerLazySingleton(ShortenUrlHistoryStore.new);

    i.registerFactory(
      () => ShortenUrlDatasource(
        dio,
        i.get(),
      ),
    );

    i.registerFactory(
      () => const DeviceRuntimeDatasource(),
    );

    i.registerFactory<DeviceRuntimeRepository>(
      () => DeviceRuntimeRepositoryImpl(
        i.get(),
      ),
    );

    i.registerFactory<ShortenUrlRepository>(
      () => ShortenUrlRepositoryImpl(i.get()),
    );

    i.registerSingleton(MicrophoneChannel(AudioRecorder()));

    i.registerFactory(() => MicrophoneDatasource(i.get()));

    i.registerFactory(MicrophoneCaptureTransformer.new);

    i.registerFactory<MicrophoneRepository>(
      () => MicrophoneRepositoryImpl(i.get(), i.get()),
    );

    i.registerSingleton(DetectionConfigStore());

    i.registerFactory(PitchDetector.new);

    i.registerFactory(PitchClassFormat.new);

    i.registerFactory(ViolinOpenStringLocator.new);

    i.registerFactory(AudioSampleStore.new);

    i.registerFactory(
      () => AudioProcessingDatasource(i.get(), i.get(), i.get(), i.get()),
    );

    i.registerFactory<AudioProcessingRepository>(
      () => AudioProcessingRepositoryImpl(i.get(), i.get()),
    );

    i.registerFactory(
      () => const ShaderDatasource(),
    );

    i.registerFactory<ShaderRepository>(
      () => ShaderRepositoryImpl(i.get()),
    );
  }

  static void restart() {
    _app.reset();
  }

  static T get<T extends Object>({
    dynamic param1,
    dynamic param2,
    String? instanceName,
    Type? type,
  }) => _app.get();

  static void registerSingleton<T extends Object>(T instance) {
    _app.registerSingleton(instance);
  }
}
