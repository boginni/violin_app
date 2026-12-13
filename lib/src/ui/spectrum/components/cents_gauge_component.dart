import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

class CentsGaugeComponent extends StatelessWidget {
  const CentsGaugeComponent({
    super.key,
    required this.centsOffset,
    required this.color,
  });

  final double centsOffset;
  final Color color;

  static const _maxCents = 50.0;

  @override
  Widget build(BuildContext context) {
    final fraction = centsOffset.clamp(-_maxCents, _maxCents) / _maxCents;

    return SizedBox(
      width: 220,
      height: 24,
      child: Stack(
        alignment: .center,
        children: [
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: context.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Container(width: 2, height: 24, color: context.colorScheme.outline),
          Align(
            alignment: Alignment(fraction, 0),
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(color: color, shape: .circle),
            ),
          ),
        ],
      ),
    );
  }
}
