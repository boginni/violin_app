import 'dart:ui';

import 'package:error_handler_with_result/error_handler_with_result.dart';

abstract interface class ShaderRepository {
  Future<Result<FragmentProgram>> get();

  Future<Result<FragmentProgram>> getFromPath(String path);
}
