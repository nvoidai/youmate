import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/app/controller/app_navigation_bloc.dart';
import 'package:youmate/app/controller/app_navigation_event.dart';
import 'package:youmate/core/widgets/section_title.dart';
import 'package:youmate/features/ideas/controller/ideas_bloc.dart';
import 'package:youmate/features/ideas/controller/ideas_event.dart';
import 'package:youmate/features/ideas/controller/ideas_state.dart';
import 'package:youmate/features/ideas/model/date_idea_model.dart';

class IdeasPage extends StatelessWidget {
  const IdeasPage({super.key});

  @override
  Widget build(BuildContext context) => BlocListener<IdeasBloc, IdeasState>(
    listenWhen: (previous, current) =>
        previous.planCreated != current.planCreated ||
        previous.errorMessage != current.errorMessage,
    listener: (context, state) {
      if (state.planCreated) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Date plan sent to your match.')),
        );
      } else if (state.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.errorMessage!)),
        );
      }
    },
    child: BlocBuilder<IdeasBloc, IdeasState>(
    builder: (context, state) {
      final visibleIdeas = state.visibleIdeas;
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            Text('Ideas', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            const Text('Thoughtful ways to spend time together.', style: TextStyle(color: YouMateColors.muted, fontSize: 13)),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [YouMateColors.navy, Color(0xFF6C63D9), YouMateColors.primary], begin: Alignment.topLeft, end: Alignment.bottomRight)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 26),
                  const SizedBox(height: 12),
                  const Text('Date planner', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text('Pick a café, add an activity, share the plan with your match.', style: TextStyle(color: Colors.white, height: 1.35)),
                  const SizedBox(height: 16),
                  FilledButton.tonalIcon(
                    onPressed: () => _openPlanSheet(context),
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: const Text('Plan a date'),
                    style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: YouMateColors.navy),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            if (state.offers.isNotEmpty) ...[
              const SectionTitle('Local partner offers'),
              const SizedBox(height: 10),
              ...state.offers.map((offer) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _PartnerOfferCard(offer: offer),
              )),
              const SizedBox(height: 12),
            ],
            const SectionTitle('Make a plan'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: DateIdeaModel.categories.map((category) => _IdeaChip(
                label: category,
                selected: state.category == category,
                onTap: () => context.read<IdeasBloc>().add(IdeaCategorySelected(category)),
              )).toList(),
            ),
            const SizedBox(height: 14),
            ...visibleIdeas.map((idea) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _IdeaCard(
                idea: idea,
                onTap: () => _openPlanSheet(context, activity: idea.title),
              ),
            )),
          ],
        ),
      );
    },
  ),
  );

  Future<void> _openPlanSheet(BuildContext context, {String activity = 'Choose an activity'}) async {
    final hostContext = context;
    final defaultDate = DateTime.now().add(const Duration(days: 2));
    context.read<IdeasBloc>().add(DatePlanActivitySelected(activity));
    context.read<IdeasBloc>().add(DatePlanDateChanged(defaultDate));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: YouMateColors.background,
      builder: (sheetContext) => BlocBuilder<IdeasBloc, IdeasState>(
        builder: (context, state) => Padding(
          padding: EdgeInsets.fromLTRB(22, 8, 22, MediaQuery.of(context).viewInsets.bottom + 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Plan a date', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              const Text('Share an idea with a match. The other person must confirm.', style: TextStyle(color: YouMateColors.muted, fontSize: 12)),
              const SizedBox(height: 18),
              DropdownButtonFormField<int>(
                value: state.selectedMatchId,
                decoration: const InputDecoration(
                  labelText: 'Send to match',
                  prefixIcon: Icon(Icons.favorite_outline_rounded),
                ),
                items: state.matches.map((match) {
                  final name = (match['name'] ?? 'Your match').toString();
                  final id = (match['match_id'] as num).toInt();
                  return DropdownMenuItem<int>(value: id, child: Text(name));
                }).toList(),
                onChanged: (value) => context.read<IdeasBloc>().add(DatePlanMatchSelected(value)),
              ),
              const SizedBox(height: 12),
              if (state.savedPlaces.isEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      const Icon(Icons.place_outlined, color: YouMateColors.primary),
                      const SizedBox(width: 9),
                      const Expanded(
                        child: Text('No saved venue yet. Save a café or restaurant from Places to attach it to this plan.', style: TextStyle(fontSize: 11, color: YouMateColors.muted)),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          hostContext.read<AppNavigationBloc>().add(const AppNavigationSelected(1));
                        },
                        child: const Text('Places'),
                      ),
                    ],
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  value: state.selectedGooglePlaceId,
                  decoration: const InputDecoration(
                    labelText: 'Saved venue',
                    prefixIcon: Icon(Icons.place_rounded),
                  ),
                  items: state.savedPlaces.map((place) {
                    final id = (place['google_place_id'] ?? '').toString();
                    final name = (place['place_name'] ?? 'Saved place').toString();
                    return DropdownMenuItem<String>(value: id, child: Text(name, overflow: TextOverflow.ellipsis));
                  }).toList(),
                  onChanged: (value) => context.read<IdeasBloc>().add(DatePlanPlaceSelected(value)),
                ),
              const SizedBox(height: 9),
              _sheetOption(Icons.auto_awesome_rounded, 'Activity', activity),
              const SizedBox(height: 9),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_rounded, color: YouMateColors.primary),
                title: const Text('Date'),
                subtitle: Text('${(state.selectedDate ?? defaultDate).day}/${(state.selectedDate ?? defaultDate).month}/${(state.selectedDate ?? defaultDate).year}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: state.selectedDate ?? defaultDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) context.read<IdeasBloc>().add(DatePlanDateChanged(date));
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.schedule_rounded, color: YouMateColors.primary),
                title: const Text('Time'),
                subtitle: Text(state.selectedTime.format(context)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: state.selectedTime,
                  );
                  if (time != null) context.read<IdeasBloc>().add(DatePlanTimeChanged(time));
                },
              ),
              const SizedBox(height: 12),
              if (state.matches.isEmpty)
                const Text(
                  'You need an active mutual match before you can send a date plan.',
                  style: TextStyle(color: YouMateColors.muted, fontSize: 12),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: state.isSaving || state.matches.isEmpty
                      ? null
                      : () => context.read<IdeasBloc>().add(const DatePlanCreated()),
                  child: state.isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Create and send date plan'),
                ),
              ),
              if (state.planCreated)
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text('Your match can now accept or decline this plan in Inbox.'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetOption(IconData icon, String title, String subtitle) => Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)), child: Row(children: [Icon(icon, color: YouMateColors.primary), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), Text(subtitle, style: const TextStyle(fontSize: 12, color: YouMateColors.muted))])), const Icon(Icons.chevron_right_rounded, color: YouMateColors.muted)]));
}

class _IdeaChip extends StatelessWidget {
  const _IdeaChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(99), child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9), decoration: BoxDecoration(color: selected ? YouMateColors.navy : Colors.white, borderRadius: BorderRadius.circular(99)), child: Text(label, style: TextStyle(color: selected ? Colors.white : YouMateColors.muted, fontSize: 12, fontWeight: FontWeight.w700))));
}

class _IdeaCard extends StatelessWidget {
  const _IdeaCard({required this.idea, required this.onTap});
  final DateIdeaModel idea;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: Colors.white, borderRadius: BorderRadius.circular(20), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [Container(width: 62, height: 68, decoration: BoxDecoration(color: idea.color.withValues(alpha: .15), borderRadius: BorderRadius.circular(15)), child: Icon(idea.icon, color: idea.color, size: 28)), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(idea.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)), const SizedBox(height: 4), Text(idea.subtitle, style: const TextStyle(fontSize: 11, color: YouMateColors.muted)), const SizedBox(height: 5), Text(idea.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: YouMateColors.muted))])), const Icon(Icons.chevron_right_rounded, color: YouMateColors.muted)]))));
}

class _PartnerOfferCard extends StatelessWidget {
  const _PartnerOfferCard({required this.offer});

  final Map<String, dynamic> offer;

  @override
  Widget build(BuildContext context) {
    final title = (offer['title'] ?? 'Partner offer').toString();
    final business = (offer['business_name'] ?? 'Local partner').toString();
    final discount = (offer['discount_label'] ?? '').toString();
    final city = (offer['city'] ?? '').toString();
    final code = (offer['offer_code'] ?? '').toString();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: YouMateColors.blush,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.local_offer_rounded, color: YouMateColors.primary),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(business, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                const SizedBox(height: 3),
                Text(title, style: const TextStyle(fontSize: 12)),
                if (city.isNotEmpty)
                  Text(city, style: const TextStyle(color: YouMateColors.muted, fontSize: 10)),
                if (discount.isNotEmpty)
                  Text(discount, style: const TextStyle(color: YouMateColors.primary, fontWeight: FontWeight.w800, fontSize: 11)),
              ],
            ),
          ),
          if (code.isNotEmpty)
            IconButton(
              tooltip: 'Copy offer code',
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Offer code copied.')),
                  );
                }
              },
              icon: const Icon(Icons.confirmation_number_outlined, color: YouMateColors.primary),
            ),
        ],
      ),
    );
  }
}
