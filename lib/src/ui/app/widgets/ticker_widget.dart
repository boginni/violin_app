import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class TickerWidget extends StatefulWidget {
  const TickerWidget({
    super.key,
    required this.builder,
  });

  final Widget Function(Duration elapsed) builder;

  @override
  State<TickerWidget> createState() => _TickerWidgetState();
}

class _TickerWidgetState extends State<TickerWidget>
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
    return ValueListenableBuilder(
      valueListenable: elapsedTime,
      builder: (context, elapsed, child) {
        return widget.builder(elapsed);
      },
    );
  }
}
