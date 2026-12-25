import 'package:flutter/material.dart';
import '../ai.dart';
import '../art.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'workspace.dart';

const _weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
const _monthShort = ['янв', 'фев', 'мар', 'апр', 'мая', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'];

Future<void> showNewTopicSheet(BuildContext context) async {
  final topic = await showWarmSheet<Topic>(context, (ctx) => const _NewTopicSheet());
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
        return ad != bd ? ad.compareTo(bd) : b.createdAt.compareTo(a.createdAt);
      });
    final byFilter = switch (_filter) { 1 => all.where((t) => t.stage != TopicStage.done).toList(), 2 => all.where((t) => t.stage == TopicStage.done).toList(), _ => all };
    final q = _search.text.trim().toLowerCase();
    final list = q.isEmpty ? byFilter : byFilter.where((t) => '${t.title} ${t.note} ${t.category}'.toLowerCase().contains(q)).toList();
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionHeader(
            title: 'Темы',
            trailing: Pill('+ Новая', selected: true, small: true, onTap: () => showNewTopicSheet(context)),
          ),
          const SizedBox(height: 14),
          WarmField(controller: _search, hint: 'Поиск темы', prefixIcon: Icons.search_rounded, onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          Row(children: [
            Pill('Все', selected: _filter == 0, onTap: () => setState(() => _filter = 0)),
            const SizedBox(width: 8),
            Pill('В работе', selected: _filter == 1, color: Palette.accent, onTap: () => setState(() => _filter = 1)),
            const SizedBox(width: 8),
            Pill('Готово', selected: _filter == 2, color: Palette.sage, onTap: () => setState(() => _filter = 2)),
          ]),
          const SizedBox(height: 16),
          if (list.isEmpty)
            SurfaceCard(
              radius: 28,
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                const CoupleSceneArt(size: 130, variant: 1),
                const SizedBox(height: 14),
                Text(q.isNotEmpty ? 'Ничего не нашлось' : 'Тем пока нет', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: 14),
                PrimaryButton(label: 'Новая тема', icon: Icons.add_rounded, accent: true, onTap: () => showNewTopicSheet(context)),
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
    return SurfaceCard(
      radius: 26,
      padding: const EdgeInsets.all(18),
      tint: c,
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Pill(topic.category, selected: true, color: c, small: true),
          const SizedBox(width: 6),
          Pill(done ? 'Готово' : topic.stage.shortLabel, icon: done ? Icons.check_rounded : null, color: done ? Palette.sage : Palette.plum, small: true),
          const Spacer(),
          const Icon(Icons.arrow_outward_rounded, size: 18, color: Palette.faint),
        ]),
        const SizedBox(height: 11),
        Text(topic.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 23)),
        if (done && agreement != null) ...[
          const SizedBox(height: 6),
          Text(agreement!.decision, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.sage, fontWeight: FontWeight.w700)),
        ],
        if (topic.agreedAt != null) ...[
          const SizedBox(height: 10),
          Row(children: [
            Icon(Icons.schedule_rounded, size: 14, color: topic.timeConfirmed ? Palette.sage : Palette.ochre),
            const SizedBox(width: 6),
            Expanded(child: Text(fmtWhen(topic.agreedAt!), style: Theme.of(context).textTheme.bodySmall)),
            Text(topic.timeConfirmed ? 'согласовано' : 'ожидание', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: topic.timeConfirmed ? Palette.sage : Palette.ochre, fontWeight: FontWeight.w700)),
          ]),
        ],
        if (!done) ...[const SizedBox(height: 12), FlowRail(stage: topic.stage)],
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
      setState(() => _error = 'Назовите тему');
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
            Pill('Подсказка ИИ', icon: Icons.auto_awesome_rounded, selected: true, onTap: _suggest),
          ]),
          const SizedBox(height: 14),
          WarmField(controller: _title, hint: 'Например, как делить быт', label: 'Тема', onChanged: (_) => setState(() => _error = '')),
          const SizedBox(height: 12),
          Wrap(spacing: 7, runSpacing: 7, children: [for (final c in categories) Pill(c, selected: _category == c, color: categoryColor(c), onTap: () => setState(() => _category = c))]),
          const SizedBox(height: 12),
          WarmField(controller: _note, hint: 'Коротко: что важно обсудить?', label: 'Контекст', maxLines: 3, minLines: 2, keyboardType: TextInputType.multiline),
          const SizedBox(height: 14),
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
            for (var i = 0; i < _times.length; i++) Pill(_times[i], selected: _time == i, color: Palette.accent, onTap: () => setState(() => _time = i)),
          ]),
          if (_error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10, left: 4), child: Text(_error, style: const TextStyle(fontFamily: 'Manrope', fontSize: 12.5, fontWeight: FontWeight.w600, color: Palette.danger))),
          const SizedBox(height: 18),
          PrimaryButton(label: 'Создать тему', icon: Icons.arrow_forward_rounded, accent: true, onTap: _create),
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
          duration: const Duration(milliseconds: 200),
          width: 60,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: selected ? Palette.ink : Palette.surfaceAlt,
            border: Border.all(color: selected ? Palette.ink : Palette.border),
          ),
          child: Column(children: [
            Text(_weekdays[day.weekday - 1], style: TextStyle(fontFamily: 'Manrope', fontSize: 10.5, fontWeight: FontWeight.w600, color: selected ? Palette.surface.withValues(alpha: .75) : Palette.muted)),
            const SizedBox(height: 2),
            Text('${day.day}', style: TextStyle(fontFamily: 'Cormorant', fontSize: 22, fontWeight: FontWeight.w700, color: selected ? Palette.surface : Palette.ink, height: 1.05)),
            Text(_monthShort[day.month - 1], style: TextStyle(fontFamily: 'Manrope', fontSize: 10, fontWeight: FontWeight.w600, color: selected ? Palette.surface.withValues(alpha: .7) : Palette.faint)),
          ]),
        ),
      );
}
