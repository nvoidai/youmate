import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class YouMateButton extends StatelessWidget {
  const YouMateButton({super.key, required this.label, required this.onPressed, this.icon, this.outlined = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon ?? Icons.arrow_forward_rounded, size: 18),
        label: Text(label),
      );
    }
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon ?? Icons.arrow_forward_rounded, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: YouMateColors.primary,
        foregroundColor: Colors.white,
        shadowColor: YouMateColors.primary.withValues(alpha: .22),
      ),
    );
  }
}
