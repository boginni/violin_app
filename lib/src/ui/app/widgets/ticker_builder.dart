import 'package:flutter/material.dart';

class TickerBuilder extends StatefulWidget {
  const TickerBuilder({
    super.key,
    required this.builder,
  });

  final Widget Function(Duration elapsed) builder;

  @override
  State<TickerBuilder> createState() => _TickerBuilderState();
}

class _TickerBuilderState extends State<TickerBuilder>
    with SingleTickerProviderStateMixin {
  Duration elapsedTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    final ticker = createTicker(
      (elapsed) {
        elapsedTime = elapsed;
      },
    );

    ticker.start();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(elapsedTime);
  }
}
