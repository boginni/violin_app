import 'dart:math';

import '../../domain/dto/entities/violin_open_string_enum.dart';

class ViolinOpenStringLocator {
  const ViolinOpenStringLocator({this.centsTolerance = 35});

  final double centsTolerance;

  ViolinOpenStringEnum? locate(double frequency) {
    ViolinOpenStringEnum? closest;
    var smallestCents = double.infinity;

    for (final string in ViolinOpenStringEnum.values) {
      final cents = (1200 * (log(frequency / string.frequency) / ln2)).abs();

      if (cents < smallestCents) {
        smallestCents = cents;
        closest = string;
      }
    }

    return smallestCents <= centsTolerance ? closest : null;
  }
}
