import 'dart:ui';
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class AnimatedShaderWidget extends StatefulWidget {
  const AnimatedShaderWidget({
    super.key,
    required this.shader,
    required this.onBuild,
  });

  final void Function(Duration duration, Size size, FragmentShader shader)
  onBuild;
  final FragmentShader shader;

  @override
  State<AnimatedShaderWidget> createState() => _ShaderBuilderState();
}

class _ShaderBuilderState extends State<AnimatedShaderWidget>
    with SingleTickerProviderStateMixin {
  final elapsedTime = ValueNotifier(Duration.zero);
  late final Ticker ticker;
  @override
  void initState() {
    super.initState();
    ticker = createTicker(onTick);
    ticker.start();
  }

  void onTick(Duration elapsed) {
    elapsedTime.value = elapsed;
  }

  @override
  void dispose() {
    ticker.dispose();
    elapsedTime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: AnimatedColorsPainter(
        widget.shader,
        elapsedTime,
        widget.onBuild,
      ),
      size: MediaQuery.sizeOf(context),
    );
  }
}

class AnimatedColorsPainter extends CustomPainter {
  final FragmentShader shader;
  final ValueListenable<Duration> elapsedTime;

  final void Function(Duration duration, Size size, FragmentShader shader)
  onBuild;

  AnimatedColorsPainter(
    this.shader,
    this.elapsedTime,
    this.onBuild,
  ) : super(repaint: elapsedTime);

  @override
  void paint(Canvas canvas, Size size) {
    onBuild(elapsedTime.value, size, shader);
    final paint = Paint()..shader = shader;

    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
