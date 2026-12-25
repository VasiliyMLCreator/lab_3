import 'package:flutter/material.dart';
import '../ai.dart';
import '../art.dart';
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

  void _interview() => Navigator.push(context, MaterialPageRoute(builder: (_) => InterviewScreen(partner: widget.partner)));

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final p = store.profile(widget.partner);
    final isMe = store.active == widget.partner;
    return PageFrame(
      title: isMe ? 'О себе' : p.name,
      trailing: Avatar(name: p.name, partner: widget.partner, size: 36, ring: isMe),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SurfaceCard(
            radius: 28,
            padding: const EdgeInsets.all(18),
            tint: isMe ? Palette.accent : Palette.plum,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Avatar(name: p.name, partner: widget.partner, size: 52, ring: isMe),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, style: Theme.of(context).textTheme.headlineMedium),
                  Text(p.ready ? 'Обновлено ${p.updatedAt == null ? 'сегодня' : fmtRelative(p.updatedAt!)}' : 'История не заполнена', style: Theme.of(context).textTheme.bodySmall),
                ])),
                if (p.ready) const AiBadge(label: 'с ИИ'),
              ]),
              const SizedBox(height: 16),
              if (p.ready)
                Text(p.story, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6))
              else if (isMe) ...[
                Text('4 коротких вопроса — ИИ соберёт вашу историю.', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 14),
                PrimaryButton(label: 'Начать с ИИ', icon: Icons.auto_awesome_rounded, accent: true, onTap: _interview),
              ] else
                Text('${p.name} заполнит свою историю со своего устройства.', style: Theme.of(context).textTheme.bodyMedium),
            ]),
          ),
          if (p.ready) ...[
            if (isMe) ...[
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: SoftButton(label: 'Углубить с ИИ', icon: Icons.auto_awesome_rounded, color: Palette.accentDark, onTap: _deepen)),
                const SizedBox(width: 10),
                Expanded(child: SoftButton(label: 'Заново', icon: Icons.refresh_rounded, onTap: _interview)),
              ]),
            ],
            if (p.values.isNotEmpty) ...[const SizedBox(height: 20), _TagGroup(title: 'Ценности', items: p.values, color: Palette.accent)],
            if (p.feelings.isNotEmpty) ...[const SizedBox(height: 14), _TagGroup(title: 'Чувства', items: p.feelings, color: Palette.rose)],
            if (p.needs.isNotEmpty) ...[const SizedBox(height: 14), _TagGroup(title: 'Потребности', items: p.needs, color: Palette.plum)],
            if (p.experience.trim().isNotEmpty) ...[
              const SizedBox(height: 18),
              SurfaceCard(
                radius: 22,
                elevated: false,
                color: Palette.surfaceAlt,
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Опыт', style: Theme.of(context).textTheme.labelSmall),
                  const SizedBox(height: 6),
                  Text('«${p.experience.trim()}»', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic)),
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
        Text(title, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 8),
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
        showToast(context, 'Достаточно четырёх главных', icon: Icons.info_outline_rounded);
        return;
      }
      set.add(v);
    }
    setState(() => _error = '');
  }

  List<String> _customList() => _custom.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).map((e) => e[0].toUpperCase() + e.substring(1)).toList();

  void _next() {
    if (_step == 0 && _selected[0].isEmpty && _customList().isEmpty) {
      setState(() => _error = 'Выберите хотя бы одну ценность');
      return;
    }
    if (_step == 1 && _selected[1].isEmpty) {
      setState(() => _error = 'Отметьте хотя бы одно чувство');
      return;
    }
    if (_step == 2 && _selected[2].isEmpty) {
      setState(() => _error = 'Выберите хотя бы одну потребность');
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

  @override
  Widget build(BuildContext context) => PageFrame(
        title: 'О себе',
        trailing: AiBadge(label: '${_step + 1}/4'),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          child: _generating
              ? Padding(
                  padding: const EdgeInsets.only(top: 56),
                  child: SurfaceCard(
                    radius: 28,
                    padding: const EdgeInsets.all(24),
                    tint: Palette.accent,
                    child: Column(children: [
                      const SparkMark(size: 36),
                      const SizedBox(height: 16),
                      Text('Собираю историю', style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 12),
                      const TypingDots(),
                    ]),
                  ),
                )
              : _story.isNotEmpty
                  ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SurfaceCard(
                        radius: 26,
                        padding: const EdgeInsets.all(18),
                        tint: Palette.accent,
                        child: Text(_story, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6)),
                      ),
                      const SizedBox(height: 16),
                      PrimaryButton(label: 'Готово', icon: Icons.check_rounded, accent: true, onTap: () => Navigator.pop(context)),
                    ])
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        for (var i = 0; i < 4; i++)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: i == 3 ? 0 : 6),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 240),
                                height: 4,
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: i <= _step ? Palette.accent : Palette.border),
                              ),
                            ),
                          ),
                      ]),
                      const SizedBox(height: 14),
                      AiPanel(
                        title: interviewSteps[_step].title,
                        child: Text(interviewSteps[_step].question, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 23)),
                      ),
                      const SizedBox(height: 16),
                      if (interviewSteps[_step].options.isNotEmpty) ...[
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final o in interviewSteps[_step].options)
                            Pill(o, selected: _selected[_step].contains(o), color: _step == 0 ? Palette.accent : _step == 1 ? Palette.rose : Palette.plum, onTap: () => _toggle(o)),
                        ]),
                        const SizedBox(height: 14),
                      ],
                      if (_step == 0) WarmField(controller: _custom, hint: interviewSteps[0].noteHint, label: 'Свои слова', onChanged: (_) => setState(() => _error = '')),
                      if (_step == 1) WarmField(controller: _feelingsNote, hint: interviewSteps[1].noteHint, label: 'Как это проявляется', maxLines: 4, minLines: 3, keyboardType: TextInputType.multiline),
                      if (_step == 2) WarmField(controller: _needsNote, hint: interviewSteps[2].noteHint, label: 'Что важно', maxLines: 4, minLines: 3, keyboardType: TextInputType.multiline),
                      if (_step == 3) WarmField(controller: _experience, hint: interviewSteps[3].noteHint, label: 'Опыт', maxLines: 5, minLines: 4, keyboardType: TextInputType.multiline),
                      if (_error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10, left: 4), child: Text(_error, style: const TextStyle(fontFamily: 'Manrope', fontSize: 12.5, fontWeight: FontWeight.w600, color: Palette.danger))),
                      const SizedBox(height: 18),
                      Row(children: [
                        if (_step > 0) ...[
                          Expanded(child: SoftButton(label: 'Назад', onTap: () => setState(() => _step--))),
                          const SizedBox(width: 10),
                        ],
                        Expanded(flex: 2, child: PrimaryButton(label: _step == 3 ? 'Собрать историю' : 'Далее', icon: _step == 3 ? Icons.auto_awesome_rounded : Icons.arrow_forward_rounded, accent: _step == 3, onTap: _next)),
                      ]),
                    ]),
        ),
      );
}
