import 'package:flutter/material.dart';
import 'package:violin_l10n/violin_l10n.dart';

class ReloadButton extends StatelessWidget {
  const ReloadButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      child: Text(context.l10n.reload),
    );
  }
}
