import 'package:flutter/material.dart';

class DsPrimaryButtonWidget extends StatelessWidget {
  const DsPrimaryButtonWidget({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isSelected = false,
    this.isEnabled = true,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isSelected;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    if (isSelected) {
      return FilledButton.tonalIcon(
        onPressed: isEnabled ? onPressed : null,
        icon: Icon(icon),
        label: Text(label),
      );
    }

    return FilledButton.icon(
      onPressed: isEnabled ? onPressed : null,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
