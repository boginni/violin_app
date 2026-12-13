import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../domain/dto/entities/spectrum_analysis_entity.dart';
import '../../app/widgets/animated_shader_widget.dart';

/// TODO: choose what to draw while listening. `SpectrumBarsComponent` and
/// `SpectrumNoteComponent` are the two drafts that are not on screen.
class SpectrumListeningComponent extends StatelessWidget {
  const SpectrumListeningComponent({
    super.key,
    required this.spectrum,
    required this.program,
  });

  final SpectrumAnalysisEntity? spectrum;
  final FragmentProgram program;

  @override
  Widget build(BuildContext context) {
    if (spectrum == null) {
      return const Offstage();
    }

    return AnimatedShaderWidget(
      shader: program.fragmentShader(),
      onBuild: (time, size, shader) {
        shader.setFloat(0, size.width);
        shader.setFloat(1, size.height);
        shader.setFloat(2, time.inMilliseconds / 1000);
      },
    );
  }
}
