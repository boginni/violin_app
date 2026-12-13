import '../../domain/dto/entities/detection_config_entity.dart';

class DetectionConfigStore {
  DetectionConfigEntity _config = const DetectionConfigEntity();

  DetectionConfigEntity get() => _config;

  void set(DetectionConfigEntity config) => _config = config;
}
