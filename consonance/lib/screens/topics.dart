import 'package:flutter/material.dart';
import '../ai.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'workspace.dart';

const _weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
const _monthShort = ['янв', 'фев', 'мар', 'апр', 'мая', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'];

Future<void> showNewTopicSheet(BuildContext context) async {
  final topic = await showGlassSheet<Topic>(context, (ctx) => const _NewTopicSheet());
  if (topic != null && context.mounted) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => TopicWorkspaceScreen(topicId: topic.id)));
  }
}

class TopicsScreen extends StatefulWidget {
  const TopicsScreen({super.key});
  @override
  State<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends State<TopicsScreen> {
  final _search = TextEditingController();
  int _filter = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final all = [...store.d.topics]..sort((a, b) {
        final ad = a.stage == TopicStage.done ? 1 : 0, bd = b.stage == TopicStage.done ? 1 : 0;
        if (ad != bd) return ad.compareTo(bd);
        return b.createdAt.compareTo(a.createdAt);
      });
    final byFilter = switch (_filter) { 1 => all.where((t) => t.stage != TopicStage.done).toList(), 2 => all.where((t) => t.stage == TopicStage.done).toList(), _ => all };
    final q = _search.text.trim().toLowerCase();
    final list = q.isEmpty ? byFilter : byFilter.where((t) => '${t.title} ${t.note} ${t.category}'.toLowerCase().contains(q)).toList();
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 132),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionHeader(
            eyebrow: 'Пространство',
            title: 'Темы',
            trailing: Glass(radius: 21, blur: 16, shadow: false, padding: EdgeInsets.zero, border: Border.all(color: Palette.ink.withValues(alpha: .08)), onTap: () => showNewTopicSheet(context), child: const SizedBox(width: 42, height: 42, child: Icon(Icons.add_rounded, size: 22, color: Palette.ink))),
          ),
          const SizedBox(height: 16),
          GlassField(controller: _search, hint: 'Поиск', prefixIcon: Icons.search_rounded, onChanged: (_) => setState(() {})),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              Pill('Все', selected: _filter == 0, onTap: () => setState(() => _filter = 0)),
              const SizedBox(width: 8),
              Pill('В работе', selected: _filter == 1, color: Palette.coral, onTap: () => setState(() => _filter = 1)),
              const SizedBox(width: 8),
              Pill('Готово', selected: _filter == 2, color: Palette.mint, onTap: () => setState(() => _filter = 2)),
            ]),
          ),
          const SizedBox(height: 18),
          if (list.isEmpty)
            Glass(
              radius: 32,
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                const AiOrb(size: 56),
                const SizedBox(height: 16),
                Text(q.isNotEmpty ? 'Ничего не нашлось' : 'Тем пока нет', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text(q.isNotEmpty ? 'Попробуйте другой запрос.' : 'Создайте первую — ИИ поможет.', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                GradientButton(label: 'Новая тема', icon: Icons.add_rounded, onTap: () => showNewTopicSheet(context)),
              ]),
            )
          else
            for (final t in list) Padding(padding: const EdgeInsets.only(bottom: 12), child: _TopicCard(topic: t, agreement: store.d.agreementFor(t.id), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TopicWorkspaceScreen(topicId: t.id))))),
        ]),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({required this.topic, required this.onTap, this.agreement});
  final Topic topic;
  final Agreement? agreement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = categoryColor(topic.category);
    final done = topic.stage == TopicStage.done;
    return Glass(
      radius: 30,
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.withValues(alpha: .13), Colors.white.withValues(alpha: .55)]),
      border: Border.all(color: c.withValues(alpha: .22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Pill(topic.category, selected: true, color: c, small: true),
          const SizedBox(width: 8),
          Pill(done ? 'Завершена' : topic.stage.label, icon: done ? Icons.check_rounded : null, color: done ? Palette.mint : Palette.lilac, small: true),
          const Spacer(),
          const Icon(Icons.arrow_outward_rounded, size: 18, color: Palette.muted),
        ]),
        const SizedBox(height: 13),
        Text(topic.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26)),
        if (done && agreement != null) ...[
          const SizedBox(height: 6),
          Text(agreement!.decision, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.mint, fontWeight: FontWeight.w700)),
        ],
        const SizedBox(height: 14),
        if (topic.agreedAt != null)
          Row(children: [
            Icon(Icons.schedule_rounded, size: 15, color: topic.timeConfirmed ? Palette.mint : Palette.gold),
            const SizedBox(width: 6),
            Expanded(child: Text(fmtWhen(topic.agreedAt!), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.muted))),
            Text(topic.timeConfirmed ? 'время согласовано' : 'ждём подтверждения', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: topic.timeConfirmed ? Palette.mint : Palette.gold, fontWeight: FontWeight.w700)),
          ]),
        if (!done) ...[const SizedBox(height: 14), StageRail(stage: topic.stage)],
      ]),
    );
  }
}

class _NewTopicSheet extends StatefulWidget {
  const _NewTopicSheet();
  @override
  State<_NewTopicSheet> createState() => _NewTopicSheetState();
}

class _NewTopicSheetState extends State<_NewTopicSheet> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  static const _times = ['10:00', '12:00', '15:00', '19:00', '20:30'];
  late final List<DateTime> _days;
  String _category = categories.first;
  int _day = 0;
  int _time = 3;
  String _error = '';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _days = List.generate(5, (i) {
      final d = now.add(Duration(days: i));
      return DateTime(d.year, d.month, d.day);
    });
  }

  DateTime _chosenDate() {
    final parts = _times[_time].split(':');
    return DateTime(_days[_day].year, _days[_day].month, _days[_day].day, int.parse(parts[0]), int.parse(parts[1]));
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _suggest() {
    final s = AppScope.read(context).suggestTopic();
    _title.text = s.title;
    _note.text = s.note;
    setState(() {
      _category = s.category;
      _error = '';
    });
  }

  void _create() {
    if (_title.text.trim().isEmpty) {
      setState(() => _error = 'Назовите тему — хотя бы несколькими словами');
      return;
    }
    final base = _chosenDate();
    final slots = [base, base.add(const Duration(days: 1)), base.add(const Duration(days: 2))];
    final topic = AppScope.read(context).addTopic(title: _title.text, category: _category, note: _note.text, slots: slots, chosenSlot: 0);
    Navigator.pop(context, topic);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('Новая тема', style: Theme.of(context).textTheme.headlineMedium)),
            Pill('С ИИ', icon: Icons.auto_awesome_rounded, color: Palette.lilac, onTap: _suggest),
          ]),
          const SizedBox(height: 12),
          GlassField(controller: _title, hint: 'Например, как делить быт', label: 'Тема', onChanged: (_) => setState(() => _error = '')),
          const SizedBox(height: 14),
          Text('КАТЕГОРИЯ', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 9),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final c in categories) Pill(c, selected: _category == c, color: categoryColor(c), onTap: () => setState(() => _category = c))]),
          const SizedBox(height: 14),
          GlassField(controller: _note, hint: 'Что важно обсудить?', label: 'Контекст', maxLines: 3, minLines: 2, keyboardType: TextInputType.multiline),
          const SizedBox(height: 14),
          Text('КОГДА', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 9),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (var i = 0; i < _days.length; i++) ...[
                _DayCard(day: _days[i], selected: _day == i, onTap: () => setState(() => _day = i)),
                if (i < _days.length - 1) const SizedBox(width: 8),
              ],
            ]),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _times.length; i++) Pill(_times[i], icon: Icons.schedule_rounded, selected: _time == i, color: Palette.lilac, onTap: () => setState(() => _time = i)),
          ]),

          if (_error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10, left: 4), child: Text(_error, style: const TextStyle(fontFamily: 'Manrope', fontSize: 12.5, fontWeight: FontWeight.w600, color: Palette.danger))),
          const SizedBox(height: 18),
          GradientButton(label: 'Создать', icon: Icons.arrow_forward_rounded, onTap: _create),
        ]),
      );
}


class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.selected, required this.onTap});
  final DateTime day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        scale: .95,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: 62,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: selected ? const LinearGradient(colors: [Palette.coral, Palette.peach], begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
            color: selected ? null : Colors.white.withValues(alpha: .58),
            border: Border.all(color: selected ? Colors.transparent : Palette.ink.withValues(alpha: .07)),
            boxShadow: selected ? [BoxShadow(color: Palette.coral.withValues(alpha: .28), blurRadius: 14, offset: const Offset(0, 6))] : null,
          ),
          child: Column(children: [
            Text(_weekdays[day.weekday - 1], style: TextStyle(fontFamily: 'Manrope', fontSize: 10.5, fontWeight: FontWeight.w700, color: selected ? Colors.white.withValues(alpha: .88) : Palette.muted)),
            const SizedBox(height: 3),
            Text('${day.day}', style: TextStyle(fontFamily: 'Manrope', fontSize: 20, fontWeight: FontWeight.w800, color: selected ? Colors.white : Palette.ink, height: 1.05)),
            const SizedBox(height: 2),
            Text(_monthShort[day.month - 1], style: TextStyle(fontFamily: 'Manrope', fontSize: 10, fontWeight: FontWeight.w600, color: selected ? Colors.white.withValues(alpha: .88) : Palette.faint)),
          ]),
        ),
      );
}
