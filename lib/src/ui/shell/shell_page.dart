import 'package:flutter/material.dart';

import '../spectrum/pages/spectrum_page.dart';
import 'controller/shell_controller.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({
    required this.controller,
    super.key,
  });

  final ShellController controller;

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  ShellController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    return SpectrumPage(
      controller: controller.spectrumController,
    );
  }
}
