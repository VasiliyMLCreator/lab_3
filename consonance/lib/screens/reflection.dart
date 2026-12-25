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
    showToast(context, 'Черновик от ИИ готов', icon: Icons.auto_awesome_rounded);
  }

  void _supplement() {
    if (_insight.text.trim().isEmpty) {
      showToast(context, 'Сначала заполните поле «О себе»', icon: Icons.info_outline_rounded);
      return;
    }
    AppScope.read(context).supplementProfile(_selected, _insight.text.trim());
    showToast(context, 'История «О себе» дополнена');
  }

  Future<void> _knowledge() async {
    await showWarmSheet<void>(context, (ctx) => _KnowledgeSheet(onPick: (a) {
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
    return PageFrame(
      title: 'Рефлексия',
      trailing: Pill(isMe ? 'вы' : store.otherName, selected: true, color: isMe ? Palette.accent : Palette.plum, small: true),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(topic.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 25)),
          const SizedBox(height: 14),
          Row(children: [
            for (final p in Partner.values) ...[
              Expanded(child: _PartnerTab(partner: p, profile: store.profile(p), selected: _selected == p, done: topic.reflection(p).done, onTap: () => _switchTo(p))),
              if (p == Partner.a) const SizedBox(width: 10),
            ],
          ]),
          const SizedBox(height: 16),
          if (isMe) ...[
            Row(children: [
              Expanded(child: SoftButton(label: 'Подсказать с ИИ', icon: Icons.auto_awesome_rounded, color: Palette.accentDark, onTap: _aiDraft)),
              const SizedBox(width: 10),
              Expanded(child: SoftButton(label: 'Найти', icon: Icons.search_rounded, onTap: _knowledge)),
            ]),
            const SizedBox(height: 14),
            WarmField(controller: _resonate, hint: 'Что откликается у партнёра?', label: 'Откликается', maxLines: 5, minLines: 3, keyboardType: TextInputType.multiline),
            const SizedBox(height: 12),
            WarmField(controller: _clarify, hint: 'Что хочется прояснить?', label: 'Прояснить', maxLines: 5, minLines: 3, keyboardType: TextInputType.multiline),
            const SizedBox(height: 12),
            WarmField(controller: _insight, hint: 'Что я замечаю о себе?', label: 'О себе', maxLines: 6, minLines: 3, keyboardType: TextInputType.multiline),
            const SizedBox(height: 12),
            SoftButton(label: 'Дополнить «О себе»', icon: Icons.auto_stories_outlined, color: Palette.sage, onTap: _supplement),
            const SizedBox(height: 12),
            PrimaryButton(label: r.done ? 'Обновить' : 'Сохранить', icon: Icons.check_rounded, onTap: _save),
          ] else
            SurfaceCard(
              radius: 26,
              padding: const EdgeInsets.all(18),
              tint: Palette.plum,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Avatar(name: store.name(_selected), partner: _selected, size: 36), const SizedBox(width: 10), Expanded(child: Text(store.name(_selected), style: Theme.of(context).textTheme.titleMedium)), if (r.done) const Icon(Icons.check_circle_rounded, size: 18, color: Palette.sage)]),
                const SizedBox(height: 14),
                if (r.hasText) ...[
                  _ReflectionBlock(label: 'Откликается', text: r.resonate, color: Palette.accent),
                  _ReflectionBlock(label: 'Прояснить', text: r.clarify, color: Palette.plum),
                  _ReflectionBlock(label: 'О себе', text: r.insight, color: Palette.sage, last: true),
                ] else
                  Text('${store.name(_selected)} заполнит рефлексию со своего устройства.', style: Theme.of(context).textTheme.bodyMedium),
              ]),
            ),
          const SizedBox(height: 20),
          if (bothDone)
            AiPanel(
              title: 'Обе рефлексии готовы',
              child: PrimaryButton(label: 'Открыть ИИ-анализ', icon: Icons.auto_awesome_rounded, accent: true, onTap: _toAnalysis),
            )
          else
            SurfaceCard(
              radius: 22,
              elevated: false,
              color: Palette.surfaceAlt,
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Expanded(child: Text('Ждём: ${store.name(other)}', style: Theme.of(context).textTheme.titleMedium)),
                Pill('Синхронизация', icon: Icons.sync_rounded, selected: true, small: true, onTap: () => showSyncSheet(context)),
              ]),
            ),
        ]),
      ),
    );
  }
}

class _PartnerTab extends StatelessWidget {
  const _PartnerTab({required this.partner, required this.profile, required this.selected, required this.done, required this.onTap});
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
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: selected ? Palette.surface : Palette.surfaceAlt,
            border: Border.all(color: selected ? Palette.accent : Palette.border, width: selected ? 1.4 : 1),
          ),
          child: Row(children: [
            Avatar(name: profile.name, partner: partner, size: 32, ring: selected),
            const SizedBox(width: 8),
            Expanded(child: Text(profile.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.5))),
            Icon(done ? Icons.check_circle_rounded : Icons.circle_outlined, size: 16, color: done ? Palette.sage : Palette.faint),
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
        padding: EdgeInsets.only(bottom: last ? 0 : 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: color)), const SizedBox(width: 7), Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color))]),
          const SizedBox(height: 5),
          Text(text.trim().isEmpty ? 'Пока без ответа' : text.trim(), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: text.trim().isEmpty ? Palette.faint : Palette.ink)),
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
        Text('Найти заметку', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        WarmField(controller: _query, hint: 'Границы, пауза, я-сообщения…', prefixIcon: Icons.search_rounded, onChanged: (_) => setState(() => _open = null)),
        const SizedBox(height: 12),
        for (var i = 0; i < list.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SurfaceCard(
              radius: 20,
              elevated: false,
              color: _open == i ? Palette.surface : Palette.surfaceAlt,
              borderColor: _open == i ? Palette.accent : Palette.border,
              padding: const EdgeInsets.all(14),
              onTap: () => setState(() => _open = _open == i ? null : i),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(list[i].title, style: Theme.of(context).textTheme.titleMedium)),
                  Icon(_open == i ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 19, color: Palette.muted),
                ]),
                const SizedBox(height: 4),
                Text(list[i].summary, style: Theme.of(context).textTheme.bodySmall),
                if (_open == i) ...[
                  const SizedBox(height: 10),
                  Text(list[i].body, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Palette.ink)),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: 'Взять в рефлексию',
                    icon: Icons.add_rounded,
                    height: 44,
                    accent: true,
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
