import 'package:flutter/material.dart';
import '../ai.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'analysis.dart';

class ReflectionScreen extends StatefulWidget {
  const ReflectionScreen({super.key, required this.topicId});
  final String topicId;
  @override
  State<ReflectionScreen> createState() => _ReflectionScreenState();
}

class _ReflectionScreenState extends State<ReflectionScreen> {
  final _resonate = TextEditingController();
  final _clarify = TextEditingController();
  final _insight = TextEditingController();
  late Partner _selected;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _selected = AppScope.read(context).active;
    _load();
  }

  @override
  void dispose() {
    _resonate.dispose();
    _clarify.dispose();
    _insight.dispose();
    super.dispose();
  }

  void _load() {
    final r = AppScope.read(context).d.topic(widget.topicId)?.reflection(_selected) ?? const Reflection();
    _resonate.text = r.resonate;
    _clarify.text = r.clarify;
    _insight.text = r.insight;
  }

  bool get _isMe => _selected == AppScope.read(context).active;

  void _save({bool silent = false}) {
    if (!_isMe) return;
    AppScope.read(context).saveReflection(widget.topicId, _selected, Reflection(resonate: _resonate.text.trim(), clarify: _clarify.text.trim(), insight: _insight.text.trim()));
    if (!silent) showToast(context, 'Рефлексия сохранена');
  }

  void _switchTo(Partner p) {
    if (p == _selected) return;
    if (_isMe) _save(silent: true);
    setState(() {
      _selected = p;
      _load();
    });
  }

  void _become(Partner p) {
    final store = AppScope.read(context);
    if (store.active != p) store.setActive(p);
    setState(() {
      _selected = p;
      _load();
    });
  }

  void _handoff() {
    if (_isMe) _save(silent: true);
    final store = AppScope.read(context);
    final next = store.active.other;
    store.setActive(next);
    setState(() {
      _selected = next;
      _load();
    });
  }

  Future<void> _aiDraft() async {
    final store = AppScope.read(context);
    if (store.aiBusy) return;
    final p = _selected;
    final draft = await store.aiReflection(widget.topicId, p);
    if (!mounted || p != _selected) return;
    setState(() {
      _resonate.text = draft.resonate;
      _clarify.text = draft.clarify;
      _insight.text = draft.insight;
    });
    showToast(context, 'ИИ подготовил черновик — поправьте под себя', icon: Icons.auto_awesome_rounded);
  }

  void _supplement() {
    if (_insight.text.trim().isEmpty) {
      showToast(context, 'Сначала опишите, что вы замечаете о себе', icon: Icons.info_outline_rounded);
      return;
    }
    AppScope.read(context).supplementProfile(_selected, _insight.text.trim());
    showToast(context, 'История «О себе» дополнена');
  }

  Future<void> _knowledge() async {
    await showGlassSheet<void>(context, (ctx) => _KnowledgeSheet(onPick: (a) {
      final cur = _insight.text.trim();
      _insight.text = cur.isEmpty ? a.takeaway : '$cur\n\n${a.takeaway}';
    }));
  }

  void _toAnalysis() {
    final store = AppScope.read(context);
    final topic = store.d.topic(widget.topicId)!;
    if (topic.stage.index < TopicStage.analysis.index) store.setStage(topic.id, TopicStage.analysis);
    Navigator.push(context, MaterialPageRoute(builder: (_) => AnalysisScreen(topicId: topic.id)));
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final topic = store.d.topic(widget.topicId);
    if (topic == null) return const SizedBox.shrink();
    final isMe = _selected == store.active;
    final r = topic.reflection(_selected);
    final other = store.active.other;
    final bothDone = topic.reflectionsDone;
    return GlassPage(
      title: 'Рефлексия',
      eyebrow: 'Шаг 2 · ${topic.category}',
      trailing: Pill(isMe ? 'это я' : 'взгляд партнёра', selected: true, color: isMe ? Palette.peach : Palette.lilac, small: true),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(topic.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26)),
          const SizedBox(height: 14),
          Row(children: [
            for (final p in Partner.values) ...[
              Expanded(child: _PartnerSwitch(partner: p, profile: store.profile(p), selected: _selected == p, done: topic.reflection(p).done, onTap: () => _switchTo(p))),
              if (p == Partner.a) const SizedBox(width: 10),
            ],
          ]),
          const SizedBox(height: 18),
          if (isMe) ...[
            Row(children: [
              Expanded(child: GlassButton(label: 'Подсказать с ИИ', icon: Icons.auto_awesome_rounded, accent: Palette.lilac, onTap: _aiDraft)),
              const SizedBox(width: 10),
              Expanded(child: GlassButton(label: 'Найти', icon: Icons.search_rounded, onTap: _knowledge)),
            ]),
            const SizedBox(height: 16),
            GlassField(controller: _resonate, hint: 'Что откликается у партнёра?', label: 'Откликается', maxLines: 5, minLines: 3, keyboardType: TextInputType.multiline),
            const SizedBox(height: 14),
            GlassField(controller: _clarify, hint: 'Что хочется прояснить?', label: 'Прояснить', maxLines: 5, minLines: 3, keyboardType: TextInputType.multiline),
            const SizedBox(height: 14),
            GlassField(controller: _insight, hint: 'Что я замечаю о себе?', label: 'О себе', maxLines: 6, minLines: 3, keyboardType: TextInputType.multiline),
            const SizedBox(height: 12),
            GlassButton(label: 'Дополнить «О себе»', icon: Icons.auto_stories_rounded, accent: Palette.mint, onTap: _supplement),
            const SizedBox(height: 14),
            GradientButton(label: r.done ? 'Обновить' : 'Сохранить', icon: Icons.check_rounded, onTap: _save),
          ] else ...[
            Glass(
              radius: 28,
              padding: const EdgeInsets.all(18),
              gradient: LinearGradient(colors: [Palette.lilac.withValues(alpha: .13), Colors.white.withValues(alpha: .55)]),
              border: Border.all(color: Palette.lilac.withValues(alpha: .22)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Avatar(name: store.name(_selected), partner: _selected, size: 38, ring: true), const SizedBox(width: 10), Expanded(child: Text('Рефлексия · ${store.name(_selected)}', style: Theme.of(context).textTheme.titleMedium)), if (r.done) const Icon(Icons.check_circle_rounded, size: 18, color: Palette.mint)]),
                const SizedBox(height: 14),
                if (r.hasText) ...[
                  _ReflectionBlock(label: 'Что откликается', text: r.resonate, color: Palette.peach),
                  _ReflectionBlock(label: 'Что хочется прояснить', text: r.clarify, color: Palette.lilac),
                  _ReflectionBlock(label: 'Что замечаю о себе', text: r.insight, color: Palette.mint, last: true),
                ] else
                  Text('${store.name(_selected)} ещё не заполнил(а) рефлексию.', style: Theme.of(context).textTheme.bodyMedium),
              ]),
            ),
            const SizedBox(height: 14),
            GradientButton(label: 'Продолжить как ${store.name(_selected)}', icon: Icons.edit_rounded, onTap: () => _become(_selected)),
          ],
          const SizedBox(height: 22),
          if (bothDone)
            AiPanel(
              title: 'Готово',
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                GradientButton(label: topic.stage.index > TopicStage.analysis.index ? 'Открыть ИИ-анализ' : 'Собрать ИИ-анализ', icon: Icons.auto_awesome_rounded, onTap: _toAnalysis),
              ]),
            )
          else
            Glass(
              radius: 24,
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Осталось: ${store.name(other)}', style: Theme.of(context).textTheme.titleMedium),
                ])),
                const SizedBox(width: 10),
                Pill(isMe ? 'Передать телефон' : 'Продолжить', icon: Icons.swap_horiz_rounded, color: Palette.peach, onTap: isMe ? _handoff : () => _become(_selected)),
              ]),
            ),
        ]),
      ),
    );
  }
}

class _PartnerSwitch extends StatelessWidget {
  const _PartnerSwitch({required this.partner, required this.profile, required this.selected, required this.done, required this.onTap});
  final Partner partner;
  final Profile profile;
  final bool selected;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        scale: .97,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: selected ? Palette.coral.withValues(alpha: .16) : Colors.white.withValues(alpha: .55),
            border: Border.all(color: selected ? Palette.peach.withValues(alpha: .55) : Palette.ink.withValues(alpha: .07)),
          ),
          child: Row(children: [
            Avatar(name: profile.name, partner: partner, size: 34, ring: selected),
            const SizedBox(width: 8),
            Expanded(child: Text(profile.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.5))),
            Icon(done ? Icons.check_circle_rounded : Icons.circle_outlined, size: 16, color: done ? Palette.mint : Palette.faint),
          ]),
        ),
      );
}

class _ReflectionBlock extends StatelessWidget {
  const _ReflectionBlock({required this.label, required this.text, required this.color, this.last = false});
  final String label;
  final String text;
  final Color color;
  final bool last;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: color)), const SizedBox(width: 7), Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color))]),
          const SizedBox(height: 6),
          Text(text.trim().isEmpty ? 'Пока без ответа' : text.trim(), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: text.trim().isEmpty ? Palette.faint : Palette.ink, height: 1.5)),
        ]),
      );
}

class _KnowledgeSheet extends StatefulWidget {
  const _KnowledgeSheet({required this.onPick});
  final ValueChanged<Article> onPick;
  @override
  State<_KnowledgeSheet> createState() => _KnowledgeSheetState();
}

class _KnowledgeSheetState extends State<_KnowledgeSheet> {
  final _query = TextEditingController();
  int? _open;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = searchKnowledge(_query.text);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Найти информацию', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text('Короткие заметки для размышления.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 14),
        GlassField(controller: _query, hint: 'Например, границы, пауза, я-сообщения', prefixIcon: Icons.search_rounded, onChanged: (_) => setState(() => _open = null)),
        const SizedBox(height: 14),
        if (list.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('Ничего не нашлось. Попробуйте другой запрос.', style: Theme.of(context).textTheme.bodyMedium))),
        for (var i = 0; i < list.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Glass(
              radius: 22,
              blur: 14,
              shadow: false,
              padding: const EdgeInsets.all(14),
              onTap: () => setState(() => _open = _open == i ? null : i),
              gradient: _open == i ? LinearGradient(colors: [Palette.lilac.withValues(alpha: .18), Colors.white.withValues(alpha: .55)]) : null,
              border: Border.all(color: _open == i ? Palette.lilac.withValues(alpha: .35) : Palette.ink.withValues(alpha: .07)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(list[i].title, style: Theme.of(context).textTheme.titleMedium)),
                  Pill(list[i].category, small: true, color: Palette.lilac),
                  const SizedBox(width: 6),
                  Icon(_open == i ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 19, color: Palette.muted),
                ]),
                const SizedBox(height: 5),
                Text(list[i].summary, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.muted)),
                if (_open == i) ...[
                  const SizedBox(height: 12),
                  Text(list[i].body, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Palette.ink, height: 1.55)),
                  const SizedBox(height: 12),
                  Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: Palette.mint.withValues(alpha: .10), border: Border.all(color: Palette.mint.withValues(alpha: .22))), child: Row(children: [const Icon(Icons.lightbulb_outline_rounded, size: 16, color: Palette.mint), const SizedBox(width: 8), Expanded(child: Text(list[i].takeaway, style: const TextStyle(fontFamily: 'Manrope', fontSize: 12.5, fontWeight: FontWeight.w600, color: Palette.ink, height: 1.4)))])),
                  const SizedBox(height: 12),
                  GradientButton(
                    label: 'Взять в размышление',
                    icon: Icons.add_rounded,
                    height: 46,
                    onTap: () {
                      widget.onPick(list[i]);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ]),
            ),
          ),
      ]),
    );
  }
}
