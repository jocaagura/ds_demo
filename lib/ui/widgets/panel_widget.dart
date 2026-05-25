import 'package:flutter/material.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

class PanelWidget extends StatelessWidget {
  const PanelWidget({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ModelDsExtendedTokens tokens = context.dsTokens;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(tokens.borderRadiusLg),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(padding: EdgeInsets.all(tokens.spacing), child: child),
    );
  }
}
