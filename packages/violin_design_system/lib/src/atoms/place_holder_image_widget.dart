import 'package:flutter/material.dart';
import 'package:violin_assets/violin_assets.dart';

class PlaceHolderImageWidget extends StatelessWidget {
  const PlaceHolderImageWidget({
    super.key,
    this.size,
  });

  final double? size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      ViolinAssetsResources.placeholderImagePng,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
