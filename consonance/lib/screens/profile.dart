import 'package:flutter/material.dart';
import '../ai.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.partner});
  final Partner partner;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _deepen() async {
    final store = AppScope.read(context);
    if (store.aiBusy) return;
    await store.deepenProfile(widget.partner);
    if (!mounted) return;
    showToast(context, 'История стала глубже');
  }

  void _interview() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => InterviewScreen(partner: widget.partner)));
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final p = store.profile(widget.partner);
    final isMe = store.active == widget.partner;
    return GlassPage(
      title: 'О себе',
      eyebrow: widget.partner == Partner.a ? 'История партнёра A' : 'История партнёра B',
      trailing: Avatar(name: p.name, partner: widget.partner, size: 38, ring: true),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Glass(
            radius: 32,
            padding: const EdgeInsets.all(20),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Palette.coral.withValues(alpha: .16), Colors.white.withValues(alpha: .55), Palette.lilac.withValues(alpha: .10)]),
            border: Border.all(color: Palette.peach.withValues(alpha: .22)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Avatar(name: p.name, partner: widget.partner, size: 58, ring: true),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 3),
                  Text(p.ready ? 'История обновлена ${p.updatedAt == null ? 'сегодня' : fmtRelative(p.updatedAt!)}' : 'История пока не заполнена', style: Theme.of(context).textTheme.bodySmall),
                ])),
                if (p.ready) const AiBadge(label: 'с ИИ'),
              ]),
              const SizedBox(height: 18),
              if (p.ready)
                Text(p.story, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.62))
              else ...[
                Text('ИИ задаст 4 вопроса и соберёт историю.', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 16),
                GradientButton(
                  label: isMe ? 'Начать с ИИ' : 'Заполнить как ${p.name}',
                  icon: Icons.auto_awesome_rounded,
                  onTap: () {
                    if (!isMe) store.setActive(widget.partner);
                    _interview();
                  },
                ),
              ],
            ]),
          ),
          if (p.ready) ...[
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: GlassButton(label: 'Углубить с ИИ', icon: Icons.auto_awesome_rounded, accent: Palette.peach, onTap: isMe ? _deepen : null)),
              const SizedBox(width: 10),
              Expanded(child: GlassButton(label: 'Интервью заново', icon: Icons.refresh_rounded, onTap: isMe ? _interview : null)),
            ]),
            if (!isMe) ...[
              const SizedBox(height: 10),
              Glass(
                radius: 22,
                padding: const EdgeInsets.all(14),
                shadow: false,
                child: Row(children: [
                  const Icon(Icons.lock_outline_rounded, size: 18, color: Palette.muted),
                  const SizedBox(width: 10),
                  Expanded(child: Text('История партнёра', style: Theme.of(context).textTheme.bodySmall)),
                  const SizedBox(width: 8),
                  Pill('Это я', icon: Icons.swap_horiz_rounded, color: Palette.peach, onTap: () => store.setActive(widget.partner)),
                ]),
              ),
            ],
            if (p.values.isNotEmpty) ...[const SizedBox(height: 22), _TagGroup(title: 'Ценности', items: p.values, color: Palette.coral)],
            if (p.feelings.isNotEmpty) ...[const SizedBox(height: 16), _TagGroup(title: 'Чувства', items: p.feelings, color: Palette.rose)],
            if (p.needs.isNotEmpty) ...[const SizedBox(height: 16), _TagGroup(title: 'Потребности', items: p.needs, color: Palette.lilac)],
            if (p.experience.trim().isNotEmpty) ...[
              const SizedBox(height: 22),
              Glass(
                radius: 26,
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [const Icon(Icons.history_edu_rounded, size: 17, color: Palette.mint), const SizedBox(width: 8), Text('ОПЫТ', style: Theme.of(context).textTheme.labelSmall)]),
                  const SizedBox(height: 10),
                  Text('«${p.experience.trim()}»', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic, height: 1.55)),
                ]),
              ),
            ],
          ],
        ]),
      ),
    );
  }
}

class _TagGroup extends StatelessWidget {
  const _TagGroup({required this.title, required this.items, required this.color});
  final String title;
  final List<String> items;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final i in items) Pill(i, selected: true, color: color)]),
      ]);
}

class InterviewScreen extends StatefulWidget {
  const InterviewScreen({super.key, required this.partner});
  final Partner partner;
  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  final _selected = List.generate(4, (_) => <String>{});
  final _custom = TextEditingController();
  final _feelingsNote = TextEditingController();
  final _needsNote = TextEditingController();
  final _experience = TextEditingController();
  int _step = 0;
  bool _generating = false;
  bool _loaded = false;
  String _story = '';
  String _error = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final p = AppScope.read(context).profile(widget.partner);
    _selected[0].addAll(p.values.where(valuePool.contains));
    _selected[1].addAll(p.feelings.where(feelingPool.contains));
    _selected[2].addAll(p.needs.where(needPool.contains));
    final custom = [...p.values.where((e) => !valuePool.contains(e)), ...p.feelings.where((e) => !feelingPool.contains(e)), ...p.needs.where((e) => !needPool.contains(e))];
    _custom.text = custom.join(', ');
    _feelingsNote.text = p.feelingsNote;
    _needsNote.text = p.needsNote;
    _experience.text = p.experience;
  }

  @override
  void dispose() {
    _custom.dispose();
    _feelingsNote.dispose();
    _needsNote.dispose();
    _experience.dispose();
    super.dispose();
  }

  void _toggle(String v) {
    final set = _selected[_step];
    if (set.contains(v)) {
      set.remove(v);
    } else {
      if (set.length >= 4) {
        showToast(context, 'Достаточно четырёх главных — остальное можно добавить словами', icon: Icons.info_outline_rounded);
        return;
      }
      set.add(v);
    }
    setState(() => _error = '');
  }

  List<String> _customList() => _custom.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).map((e) => e[0].toUpperCase() + e.substring(1)).toList();

  void _next() {
    if (_step == 0 && _selected[0].isEmpty && _customList().isEmpty) {
      setState(() => _error = 'Выбери хотя бы одну ценность или добавь свою');
      return;
    }
    if (_step == 1 && _selected[1].isEmpty) {
      setState(() => _error = 'Отметь хотя бы одно чувство');
      return;
    }
    if (_step == 2 && _selected[2].isEmpty) {
      setState(() => _error = 'Выбери хотя бы одну потребность');
      return;
    }
    if (_step < 3) {
      setState(() {
        _step++;
        _error = '';
      });
      return;
    }
    _finish();
  }

  Future<void> _finish() async {
    setState(() {
      _generating = true;
      _error = '';
    });
    final values = {..._selected[0], ..._customList()}.take(4).toList();
    final story = await AppScope.read(context).completeInterview(
      widget.partner,
      values: values,
      feelings: _selected[1].toList(),
      needs: _selected[2].toList(),
      feelingsNote: _feelingsNote.text.trim(),
      needsNote: _needsNote.text.trim(),
      experience: _experience.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _generating = false;
      _story = story;
    });
  }

  void _reset() {
    for (final s in _selected) {
      s.clear();
    }
    _custom.clear();
    _feelingsNote.clear();
    _needsNote.clear();
    _experience.clear();
    setState(() {
      _step = 0;
      _story = '';
      _error = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).profile(widget.partner);
    return GlassPage(
      title: 'О себе',
      eyebrow: 'История · ${p.name}',
      trailing: const AiBadge(label: '4 вопроса'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        child: _generating
            ? Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Glass(
                  radius: 32,
                  padding: const EdgeInsets.all(24),
                  gradient: LinearGradient(colors: [Palette.lilac.withValues(alpha: .18), Colors.white.withValues(alpha: .5)]),
                  child: Column(children: [
                    const AiOrb(size: 64),
                    const SizedBox(height: 20),
                    Text('Собираю историю', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text('Секунду…', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                    const SizedBox(height: 18),
                    const TypingDots(),
                  ]),
                ),
              )
            : _story.isNotEmpty
                ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [const AiBadge(label: 'История готова'), const Spacer(), const Icon(Icons.check_circle_rounded, size: 18, color: Palette.mint), const SizedBox(width: 5), Text('сохранено', style: Theme.of(context).textTheme.bodySmall)]),
                    const SizedBox(height: 14),
                    Glass(
                      radius: 30,
                      padding: const EdgeInsets.all(20),
                      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Palette.coral.withValues(alpha: .14), Colors.white.withValues(alpha: .55), Palette.lilac.withValues(alpha: .10)]),
                      child: Text(_story, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.62)),
                    ),
                    const SizedBox(height: 16),
                    GradientButton(label: 'В профиль', icon: Icons.arrow_forward_rounded, onTap: () => Navigator.pop(context)),
                    const SizedBox(height: 10),
                    GlassButton(label: 'Заново', icon: Icons.refresh_rounded, onTap: _reset),
                  ])
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      for (var i = 0; i < 4; i++)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: i == 3 ? 0 : 6),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              height: 4,
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: i <= _step ? Palette.peach : Palette.ink.withValues(alpha: .07)),
                            ),
                          ),
                        ),
                    ]),
                    const SizedBox(height: 10),
                    Text('ШАГ ${_step + 1} ИЗ 4 · ${interviewSteps[_step].title.toUpperCase()}', style: Theme.of(context).textTheme.labelSmall),
                    const SizedBox(height: 14),
                    AiPanel(
                      title: 'Вопрос',
                      trailing: Text('${_step + 1}/4', style: Theme.of(context).textTheme.bodySmall),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(interviewSteps[_step].question, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 25)),
                        const SizedBox(height: 8),
                        Text(interviewSteps[_step].hint, style: Theme.of(context).textTheme.bodyMedium),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    if (interviewSteps[_step].options.isNotEmpty) ...[
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final o in interviewSteps[_step].options)
                          Pill(o, selected: _selected[_step].contains(o), color: _step == 0 ? Palette.coral : _step == 1 ? Palette.rose : Palette.lilac, onTap: () => _toggle(o)),
                      ]),
                      const SizedBox(height: 16),
                    ],
                    if (_step == 0) GlassField(controller: _custom, hint: interviewSteps[0].noteHint, label: 'Свои слова', onChanged: (_) => setState(() => _error = '')),
                    if (_step == 1) GlassField(controller: _feelingsNote, hint: interviewSteps[1].noteHint, label: 'Как это проявляется', maxLines: 4, minLines: 3, keyboardType: TextInputType.multiline),
                    if (_step == 2) GlassField(controller: _needsNote, hint: interviewSteps[2].noteHint, label: 'Что для тебя важно', maxLines: 4, minLines: 3, keyboardType: TextInputType.multiline),
                    if (_step == 3) GlassField(controller: _experience, hint: interviewSteps[3].noteHint, label: 'Твой опыт', maxLines: 5, minLines: 4, keyboardType: TextInputType.multiline),
                    if (_error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10, left: 4), child: Text(_error, style: const TextStyle(fontFamily: 'Manrope', fontSize: 12.5, fontWeight: FontWeight.w600, color: Palette.danger))),
                    const SizedBox(height: 20),
                    Row(children: [
                      if (_step > 0) ...[
                        Expanded(child: GlassButton(label: 'Назад', icon: Icons.arrow_back_rounded, onTap: () => setState(() => _step--))),
                        const SizedBox(width: 10),
                      ],
                      Expanded(flex: 2, child: GradientButton(label: _step == 3 ? 'Собрать историю' : 'Далее', icon: _step == 3 ? Icons.auto_awesome_rounded : Icons.arrow_forward_rounded, onTap: _next)),
                    ]),
                  ]),
      ),
    );
  }
}
