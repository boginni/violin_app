import 'dart:ui';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/repositories/shader_repository.dart';
import '../datasources/shader_datasource.dart';

class ShaderRepositoryImpl implements ShaderRepository {
  final ShaderDatasource datasource;

  const ShaderRepositoryImpl(this.datasource);

  @override
  Future<Result<FragmentProgram>> get() async {
    try {
      return Result.success(await datasource.get());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<FragmentProgram>> getFromPath(String path) async {
    try {
      return Result.success(await datasource.getFromPath(path));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
