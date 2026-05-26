import 'package:flutter/material.dart';
import 'package:jocaaguraarchetype/jocaaguraarchetype.dart';

class DsCoverImageWidget extends StatelessWidget {
  const DsCoverImageWidget({
    required this.imagePath,
    required this.semanticLabel,
    super.key,
  });

  final String imagePath;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ModelDsExtendedTokens tokens = context.dsTokens;

    return AnimatedContainer(
      duration: tokens.animationDuration,
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.all(tokens.spacing),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(tokens.borderRadiusXl),
        border: Border.all(width: tokens.spacingSm, color: theme.primaryColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tokens.borderRadiusLg),
        child: AspectRatio(
          aspectRatio: 16 / 7,
          child: Image.asset(
            imagePath,
            fit: BoxFit.cover,
            semanticLabel: semanticLabel,
          ),
        ),
      ),
    );
  }
}
