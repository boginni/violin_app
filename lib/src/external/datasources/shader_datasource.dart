import 'dart:ui';

import 'package:violin_shaders/violin_shaders.dart';

class ShaderDatasource {
  const ShaderDatasource();

  Future<FragmentProgram> get() => getFromPath(ViolinShadersShaders.waveFrag);

  Future<FragmentProgram> getFromPath(String path) =>
      FragmentProgram.fromAsset(path);
}
