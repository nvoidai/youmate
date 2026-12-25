import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/core/widgets/section_title.dart';
import 'package:youmate/features/gifts/controller/gifts_bloc.dart';
import 'package:youmate/features/gifts/controller/gifts_event.dart';
import 'package:youmate/features/gifts/controller/gifts_state.dart';
import 'package:youmate/features/gifts/model/gift_model.dart';

class GiftsPage extends StatelessWidget {
  const GiftsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<GiftsBloc, GiftsState>(
    builder: (context, state) {
      final visible = state.visibleGifts;
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            Text('Gifts', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            const Text('A little something to make the moment special.', style: TextStyle(color: YouMateColors.muted, fontSize: 13)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xFF5C3326), Color(0xFFA06A50), Color(0xFFF08A9B)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 28),
                  SizedBox(height: 12),
                  Text('Say it with a gift', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  SizedBox(height: 5),
                  Text('Curated picks for dates, birthdays and anniversaries.', style: TextStyle(color: Colors.white, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: GiftModel.categories.map((category) => Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: state.category == category,
                    onSelected: (_) => context.read<GiftsBloc>().add(GiftCategorySelected(category)),
                    selectedColor: YouMateColors.navy,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(color: state.category == category ? Colors.white : YouMateColors.muted, fontWeight: FontWeight.w700, fontSize: 12),
                    side: const BorderSide(color: YouMateColors.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                  ),
                )).toList(),
              ),
            ),
            const SizedBox(height: 16),
            SectionTitle(state.category == 'All' ? 'Under ₹1,000' : state.category, action: '${visible.length} picks'),
            const SizedBox(height: 10),
            if (state.isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator(color: YouMateColors.primary)),
              )
            else if (visible.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No active gifts are available right now.', textAlign: TextAlign.center),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: visible.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: .77),
                itemBuilder: (context, index) => _GiftCard(
                  gift: visible[index],
                  onTap: () => _openGiftDetail(context, visible[index]),
                ),
              ),
            const SizedBox(height: 14),
            const Text('Affiliate links: YouMate may earn a commission if you buy. Price and stock are provided by the merchant and can change.', style: TextStyle(color: YouMateColors.muted, fontSize: 11, height: 1.4)),
          ],
        ),
      );
    },
  );

  void _openGiftDetail(BuildContext context, GiftModel gift) {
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
              child: gift.imageUrl == null
                  ? Icon(gift.icon, color: gift.color, size: 60)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.network(
                        gift.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(gift.icon, color: gift.color, size: 60),
                      ),
                    ),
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
                onPressed: () async {
                  Navigator.pop(context);
                  final bloc = context.read<GiftsBloc>();
                  final trackedUrl = await bloc.trackGiftClick(gift.id);
                  final destination = trackedUrl?.isNotEmpty == true
                      ? trackedUrl
                      : gift.productUrl;
                  final uri = Uri.tryParse(destination ?? '');
                  if (uri != null && uri.hasScheme && await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('This gift does not have an active merchant link yet.')),
                    );
                  }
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

class _GiftCard extends StatelessWidget {
  const _GiftCard({required this.gift, required this.onTap});
  final GiftModel gift;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: Colors.white, borderRadius: BorderRadius.circular(18), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18), child: Padding(padding: const EdgeInsets.all(11), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(
  child: Container(
    width: double.infinity,
    decoration: BoxDecoration(color: gift.color.withValues(alpha: .16), borderRadius: BorderRadius.circular(14)),
    child: gift.imageUrl == null || gift.imageUrl!.isEmpty
        ? Icon(gift.icon, color: gift.color, size: 46)
        : ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              gift.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Icon(gift.icon, color: gift.color, size: 46),
            ),
          ),
  ),
), const SizedBox(height: 9), Text(gift.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(gift.price, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: YouMateColors.primary)), const SizedBox(height: 3), Text(gift.merchant, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: YouMateColors.muted))]))));
}
