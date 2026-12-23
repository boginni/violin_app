import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../violin_shaders_shaders.g.dart';

class ExampleShaderWidget extends StatefulWidget {
  const ExampleShaderWidget({super.key});

  @override
  State<ExampleShaderWidget> createState() => _ExampleShaderDemoState();
}

class _ExampleShaderDemoState extends State<ExampleShaderWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final _shader = ValueNotifier<ui.FragmentShader?>(null);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    _loadShader();
  }

  Future<void> _loadShader() async {
    final program = await ui.FragmentProgram.fromAsset(
      ViolinShadersShaders.exampleFrag,
    );

    if (mounted) {
      _shader.value = program.fragmentShader();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: ValueListenableBuilder(
          valueListenable: _shader,
          builder: (context, shader, child) {
            if (shader == null) {
              return const CircularProgressIndicator(color: Colors.white);
            }

            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: AnimatedColorsPainter(shader, _controller.value),
                  size: MediaQuery.sizeOf(context),
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _shader.dispose();
    super.dispose();
  }
}

/// A painter setting [shader] uniforms in the order `example.frag` declares.
///
/// The [shader] floats are `iResolution.x`, `iResolution.y` and `iTime` ([time]).
class AnimatedColorsPainter extends CustomPainter {
  final ui.FragmentShader shader;
  final double time;

  AnimatedColorsPainter(
    this.shader,
    this.time,
  );

  @override
  void paint(Canvas canvas, Size size) {
    shader.setFloat(0, size.width);
    shader.setFloat(1, size.height);
    shader.setFloat(2, time * 2);

    final paint = Paint()..shader = shader;

    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
