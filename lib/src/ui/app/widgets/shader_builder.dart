import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class ShaderBuilder extends StatefulWidget {
  const ShaderBuilder({
    super.key,
    required this.shader,
    required this.onBuild,
  });

  final void Function(Duration duration, Size size, FragmentShader shader)
  onBuild;
  final FragmentShader shader;

  @override
  State<ShaderBuilder> createState() => _ShaderBuilderState();
}

class _ShaderBuilderState extends State<ShaderBuilder>
    with SingleTickerProviderStateMixin {
  var elapsedTime = Duration.zero;
  late final Ticker ticker;
  @override
  void initState() {
    super.initState();
    ticker = createTicker(onTick);
    ticker.start();
  }

  void onTick(Duration elapsed) {
    setState(() {
      elapsedTime = elapsed;
    });
  }

  @override
  void deactivate() {
    super.deactivate();
    ticker.dispose();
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
  final Duration elapsedTime;

  final void Function(Duration duration, Size size, FragmentShader shader)
  onBuild;

  AnimatedColorsPainter(
    this.shader,
    this.elapsedTime,
    this.onBuild,
  );

  @override
  void paint(Canvas canvas, Size size) {
    onBuild(elapsedTime, size, shader);
    final paint = Paint()..shader = shader;
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
