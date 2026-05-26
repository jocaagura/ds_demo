import 'package:flutter/material.dart';
import 'package:text_responsive/text_responsive.dart';

class DsTextHeaderWidget extends StatelessWidget {
  const DsTextHeaderWidget(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.displayLarge,
      textAlign: TextAlign.start,
    );
  }
}

class DsTextSubtitleWidget extends StatelessWidget {
  const DsTextSubtitleWidget(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.titleMedium);
  }
}

class DsParagraphText extends StatelessWidget {
  const DsParagraphText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ParagraphTextWidget(
        text,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
