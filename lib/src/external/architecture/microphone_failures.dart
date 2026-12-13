import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/failures/permission_failure.dart';

class MicrophonePermissionDeniedFailure extends Failure with PermissionFailure {
  const MicrophonePermissionDeniedFailure(super.stackTrace);

  @override
  bool get isFatal => false;

  @override
  String toString() =>
      'MicrophonePermissionDeniedFailure: microphone access was denied';
}
