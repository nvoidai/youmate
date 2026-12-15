import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AvatarBadge extends StatelessWidget {
  const AvatarBadge({super.key, required this.initial, this.size = 52, this.variant = 0});
  final String initial;
  final double size;
  final int variant;

  @override
  Widget build(BuildContext context) {
    const gradients = [
      [Color(0xFF312E81), Color(0xFFD81B60)],
      [Color(0xFF6C63D9), Color(0xFFFF9A5C)],
      [Color(0xFF1E1B4B), Color(0xFF6C63D9)],
      [Color(0xFFD81B60), Color(0xFFFF9A5C)],
    ];
    final colors = gradients[variant % gradients.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Text(initial, style: TextStyle(color: Colors.white, fontSize: size * .4, fontWeight: FontWeight.w800)),
    );
  }
}
