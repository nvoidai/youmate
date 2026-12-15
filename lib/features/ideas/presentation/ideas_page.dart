import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_title.dart';

class IdeasPage extends StatefulWidget {
  const IdeasPage({super.key});
  @override
  State<IdeasPage> createState() => _IdeasPageState();
}

class _IdeasPageState extends State<IdeasPage> {
  String _selectedCategory = 'All';

  static const _ideas = [
    _Idea('Pottery for two', 'Workshop · 2 hrs · Sample price', 'Workshops', Icons.palette_rounded, Color(0xFFD9A07A), 'Try a beginner-friendly pottery class and make something together.'),
    _Idea('Open-mic night', 'Live music · Evening', 'Music', Icons.mic_rounded, Color(0xFF6C63D9), 'Find a relaxed open mic where you can listen, talk and discover local artists.'),
    _Idea('Sunset walk and chai', 'Outdoor · Free', 'Outdoors', Icons.wb_twilight_rounded, Color(0xFF6BA58B), 'Take a public walking route and stop for chai along the way.'),
    _Idea('Bookshop crawl', 'Books · 90 mins', 'Books', Icons.menu_book_rounded, Color(0xFF8B83C8), 'Pick a book for each other at two nearby bookshops.'),
  ];

  @override
  Widget build(BuildContext context) {
    final categories = ['All', 'Music', 'Workshops', 'Outdoors', 'Books'];
    final visibleIdeas = _selectedCategory == 'All'
        ? _ideas
        : _ideas.where((idea) => idea.category == _selectedCategory).toList();
    return SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 24), children: [
        Text('Ideas', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        const Text('Thoughtful ways to spend time together.', style: TextStyle(color: YouMateColors.muted, fontSize: 13)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [YouMateColors.navy, Color(0xFF6C63D9), YouMateColors.primary], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 26),
            const SizedBox(height: 12),
            const Text('Date planner', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('Pick a café, add an activity, share the plan with your match.', style: TextStyle(color: Colors.white, height: 1.35)),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(onPressed: () => _openPlanSheet(context), icon: const Icon(Icons.calendar_month_rounded), label: const Text('Plan a date'), style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: YouMateColors.navy)),
          ]),
        ),
        const SizedBox(height: 22),
        const SectionTitle('Make a plan'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: categories.map((category) => _IdeaChip(
            label: category,
            selected: _selectedCategory == category,
            onTap: () => setState(() => _selectedCategory = category),
          )).toList(),
        ),
        const SizedBox(height: 14),
        ...visibleIdeas.map((idea) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _IdeaCard(idea: idea, onTap: () => _openPlanSheet(context, activity: idea.title)))),
      ]));
  }

  Future<void> _openPlanSheet(BuildContext context, {String activity = 'Choose an activity'}) async {
    final hostContext = context;
    DateTime selectedDate = DateTime.now().add(const Duration(days: 2));
    TimeOfDay selectedTime = const TimeOfDay(hour: 17, minute: 0);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: YouMateColors.background,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setState) => Padding(
        padding: EdgeInsets.fromLTRB(22, 8, 22, MediaQuery.of(context).viewInsets.bottom + 26),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Plan a date', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('Share an idea with a match. The other person must confirm.', style: TextStyle(color: YouMateColors.muted, fontSize: 12)),
          const SizedBox(height: 18),
          _sheetOption(Icons.place_rounded, 'Venue', 'Choose a café or restaurant in Places'),
          const SizedBox(height: 9),
          _sheetOption(Icons.auto_awesome_rounded, 'Activity', activity),
          const SizedBox(height: 9),
          ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.calendar_today_rounded, color: YouMateColors.primary), title: const Text('Date'), subtitle: Text('${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'), trailing: const Icon(Icons.chevron_right), onTap: () async {
            final date = await showDatePicker(context: context, initialDate: selectedDate, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
            if (date != null) setState(() => selectedDate = date);
          }),
          ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.schedule_rounded, color: YouMateColors.primary), title: const Text('Time'), subtitle: Text(selectedTime.format(context)), trailing: const Icon(Icons.chevron_right), onTap: () async {
            final time = await showTimePicker(context: context, initialTime: selectedTime);
            if (time != null) setState(() => selectedTime = time);
          }),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () {
            Navigator.pop(sheetContext);
            ScaffoldMessenger.of(hostContext).showSnackBar(const SnackBar(content: Text('Date plan draft created. Connect the chat API to share it with a match.')));
          }, child: const Text('Create date plan'))),
        ]),
      )),
    );
  }

  Widget _sheetOption(IconData icon, String title, String subtitle) => Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)), child: Row(children: [Icon(icon, color: YouMateColors.primary), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), Text(subtitle, style: const TextStyle(fontSize: 12, color: YouMateColors.muted))])), const Icon(Icons.chevron_right_rounded, color: YouMateColors.muted)]));
}

class _Idea {
  const _Idea(this.title, this.subtitle, this.category, this.icon, this.color, this.description);
  final String title, subtitle, category, description;
  final IconData icon;
  final Color color;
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
  final _Idea idea;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: Colors.white, borderRadius: BorderRadius.circular(20), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [Container(width: 62, height: 68, decoration: BoxDecoration(color: idea.color.withValues(alpha: .15), borderRadius: BorderRadius.circular(15)), child: Icon(idea.icon, color: idea.color, size: 28)), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(idea.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)), const SizedBox(height: 4), Text(idea.subtitle, style: const TextStyle(fontSize: 11, color: YouMateColors.muted)), const SizedBox(height: 5), Text(idea.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: YouMateColors.muted))])), const Icon(Icons.chevron_right_rounded, color: YouMateColors.muted)]))));
}
