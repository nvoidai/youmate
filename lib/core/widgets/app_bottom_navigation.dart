import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({super.key, required this.index, required this.onSelect});
  final int index;
  final ValueChanged<int> onSelect;

  static const items = [
    (Icons.favorite_rounded, 'Discover'),
    (Icons.place_rounded, 'Places'),
    (Icons.auto_awesome_rounded, 'Ideas'),
    (Icons.card_giftcard_rounded, 'Gifts'),
    (Icons.chat_bubble_rounded, 'Inbox'),
  ];

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [BoxShadow(color: YouMateColors.navy.withValues(alpha: .10), blurRadius: 24, offset: const Offset(0, 7))],
          ),
          child: Row(
            children: List.generate(items.length, (i) {
              final selected = index == i;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => onSelect(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    decoration: BoxDecoration(
                      color: selected ? YouMateColors.blush : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(items[i].$1, size: 21, color: selected ? YouMateColors.primary : YouMateColors.muted),
                        const SizedBox(height: 3),
                        Text(items[i].$2, style: TextStyle(fontSize: 10.5, fontWeight: selected ? FontWeight.w800 : FontWeight.w600, color: selected ? YouMateColors.primary : YouMateColors.muted)),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      );
}
