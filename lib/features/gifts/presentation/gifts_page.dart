import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_title.dart';

class GiftsPage extends StatefulWidget {
  const GiftsPage({super.key});
  @override
  State<GiftsPage> createState() => _GiftsPageState();
}

class _GiftsPageState extends State<GiftsPage> {
  String _category = 'All';

  static const _gifts = [
    _Gift('Rose bouquet', '₹899', 'Flowers', Icons.local_florist_rounded, Color(0xFFF08A9B), 'Sample Florist'),
    _Gift('Chocolate box', '₹649', 'Sweets', Icons.cake_rounded, Color(0xFFA06A50), 'Cocoa House'),
    _Gift('Paperback set', '₹799', 'Books', Icons.menu_book_rounded, Color(0xFF8FB0D6), 'Page & Pour'),
    _Gift('Custom frame', '₹1,199', 'Keepsakes', Icons.photo_rounded, Color(0xFFE6C770), 'Made For You'),
  ];

  @override
  Widget build(BuildContext context) {
    final categories = ['All', 'Flowers', 'Sweets', 'Books', 'Keepsakes'];
    final visible = _category == 'All' ? _gifts : _gifts.where((gift) => gift.category == _category).toList();
    return SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 24), children: [
      Text('Gifts', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 4),
      const Text('A little something to make the moment special.', style: TextStyle(color: YouMateColors.muted, fontSize: 13)),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xFF5C3326), Color(0xFFA06A50), Color(0xFFF08A9B)], begin: Alignment.topLeft, end: Alignment.bottomRight)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 28), SizedBox(height: 12), Text('Say it with a gift', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)), SizedBox(height: 5), Text('Curated picks for dates, birthdays and anniversaries.', style: TextStyle(color: Colors.white, fontSize: 13))]),),
      const SizedBox(height: 18),
      SizedBox(height: 38, child: ListView(scrollDirection: Axis.horizontal, children: categories.map((category) => Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(label: Text(category), selected: _category == category, onSelected: (_) => setState(() => _category = category), selectedColor: YouMateColors.navy, backgroundColor: Colors.white, labelStyle: TextStyle(color: _category == category ? Colors.white : YouMateColors.muted, fontWeight: FontWeight.w700, fontSize: 12), side: const BorderSide(color: YouMateColors.border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99))))).toList())),
      const SizedBox(height: 16),
      SectionTitle(_category == 'All' ? 'Under ₹1,000' : _category, action: '${visible.length} picks'),
      const SizedBox(height: 10),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: visible.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: .77),
        itemBuilder: (context, index) => _GiftCard(gift: visible[index], onTap: () => _openGiftDetail(context, visible[index])),
      ),
      const SizedBox(height: 14),
      const Text('Affiliate links: YouMate may earn a commission if you buy. Price and stock are provided by the merchant and can change.', style: TextStyle(color: YouMateColors.muted, fontSize: 11, height: 1.4)),
    ]));
  }

  void _openGiftDetail(BuildContext context, _Gift gift) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: YouMateColors.background,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 130,
              width: double.infinity,
              decoration: BoxDecoration(
                color: gift.color.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(gift.icon, color: gift.color, size: 60),
            ),
            const SizedBox(height: 14),
            Text(gift.name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            Text('${gift.price} · ${gift.merchant}', style: const TextStyle(color: YouMateColors.muted)),
            const SizedBox(height: 10),
            const Text(
              'Check delivery availability, final price and return terms on the merchant website. YouMate may receive an affiliate commission.',
              style: TextStyle(fontSize: 12, color: YouMateColors.muted, height: 1.4),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Connect a merchant affiliate URL to enable shopping.')),
                  );
                },
                child: const Text('Shop at merchant'),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

class _Gift {
  const _Gift(this.name, this.price, this.category, this.icon, this.color, this.merchant);
  final String name, price, category, merchant;
  final IconData icon;
  final Color color;
}

class _GiftCard extends StatelessWidget {
  const _GiftCard({required this.gift, required this.onTap});
  final _Gift gift;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: Colors.white, borderRadius: BorderRadius.circular(18), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18), child: Padding(padding: const EdgeInsets.all(11), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Container(width: double.infinity, decoration: BoxDecoration(color: gift.color.withValues(alpha: .16), borderRadius: BorderRadius.circular(14)), child: Icon(gift.icon, color: gift.color, size: 46))), const SizedBox(height: 9), Text(gift.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(gift.price, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: YouMateColors.primary)), const SizedBox(height: 3), Text('Merchant site', style: const TextStyle(fontSize: 10, color: YouMateColors.muted))]))));
}
