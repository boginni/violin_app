import 'package:flutter/material.dart';
import '../../../domain/dto/entities/spectrum_analysis_entity.dart';

class SpectrumBarsComponent extends StatelessWidget {
  const SpectrumBarsComponent({
    super.key,
    required this.spectrum,
  });

  final SpectrumAnalysisEntity spectrum;

  @override
  Widget build(BuildContext context) {
    final pageWidth = MediaQuery.sizeOf(context).width;

    return ListView.builder(
      itemCount: spectrum.spectrum.length,
      itemBuilder: (context, index) {
        final value = spectrum.spectrum[index];

        final width = pageWidth * (value / 1000.0);

        return Row(
          mainAxisAlignment: .center,
          children: [
            Container(
              width: width.clamp(0, pageWidth),
              height: 1,
              color: Colors.red,
            ),
          ],
        );
      },
    );
  }
}
