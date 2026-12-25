import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../art.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';

class TalkScreen extends StatefulWidget {
  const TalkScreen({super.key, required this.topicId, this.initialSolution = 0});
  final String topicId;
  final int initialSolution;
  @override
  State<TalkScreen> createState() => _TalkScreenState();
}

class _TalkScreenState extends State<TalkScreen> {
  final _notes = [TextEditingController(), TextEditingController()];
  final _decision = TextEditingController();
  final _details = TextEditingController();
  Timer? _timer;
  int _phase = 0;
  int _seconds = 120;
  bool _running = false;
  int _selectedSolution = 0;
  int _review = 0;
  bool _confirmA = false;
  bool _confirmB = false;
  Agreement? _saved;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final sols = _solutions();
    _selectedSolution = widget.initialSolution.clamp(0, sols.length - 1);
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in [..._notes, _decision, _details]) {
      c.dispose();
    }
    super.dispose();
  }

  List<Solution> _solutions() {
    final a = AppScope.read(context).d.topic(widget.topicId)?.analysis?.solutions;
    return a == null || a.isEmpty
        ? const [
            Solution('Эксперимент на неделю', 'Выберите один маленький шаг и проверьте его 7 дней.', 'Видимый результат.', 'Свобода пробовать.'),
            Solution('Пауза по договорённости', 'В напряжённый момент можно взять паузу и назвать время возвращения.', 'Больше ясности.', 'Больше воздуха.'),
          ]
        : a;
  }

  void _startTimer() {
    _timer?.cancel();
    _running = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_seconds <= 1) {
        _timer?.cancel();
        setState(() {
          _seconds = 0;
          _running = false;
        });
        HapticFeedback.mediumImpact();
      } else {
        setState(() => _seconds--);
      }
    });
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    if (_seconds == 0) _seconds = 120;
    _startTimer();
    setState(() {});
  }

  void _applySolution(int i) {
    final s = _solutions()[i];
    _decision.text = s.title;
    _details.text = s.text;
  }

  void _switchPhase(int next) {
    _timer?.cancel();
    if (next == 2) {
      _running = false;
      if (_decision.text.trim().isEmpty) _applySolution(_selectedSolution.clamp(0, _solutions().length - 1));
      setState(() => _phase = 2);
      return;
    }
    setState(() {
      _phase = next;
      _seconds = 120;
    });
    _startTimer();
  }

  void _save() {
    if (_decision.text.trim().isEmpty || !_confirmA || !_confirmB) return;
    final days = [7, 14, 30][_review];
    final agreement = AppScope.read(context).saveAgreement(
      topicId: widget.topicId,
      decision: _decision.text.trim(),
      details: _details.text.trim(),
      reviewAt: DateTime.now().add(Duration(days: days)),
      confirmedBy: const ['a', 'b'],
    );
    HapticFeedback.mediumImpact();
    setState(() {
      _saved = agreement;
      _phase = 3;
    });
  }

  void _go(int tab) {
    AppScope.read(context).goTab(tab);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  String _clock(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final topic = store.d.topic(widget.topicId);
    if (topic == null) return const SizedBox.shrink();
    final a = store.d.a.name, b = store.d.b.name;
    final sols = _solutions();
    final questions = topic.analysis?.questions ?? const ['Что для тебя самое важное в этой теме?', 'Что тебе нужно, чтобы чувствовать опору?'];
    final speaker = _phase == 0 ? Partner.a : Partner.b;
    final speakerName = _phase == 0 ? a : b;
    final listenerName = _phase == 0 ? b : a;
    final prompt = _phase < questions.length ? questions[_phase] : questions.last;
    return PageFrame(
      title: 'Разговор',
      trailing: Pill(_phase == 3 ? 'готово' : '${_phase + 1}/3', selected: true, color: _phase == 3 ? Palette.sage : Palette.accent, small: true),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        child: _phase == 3 && _saved != null
            ? _SavedView(agreement: _saved!, onHistory: () => _go(2), onHome: () => _go(0))
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(topic.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 25)),
                const SizedBox(height: 14),
                _TalkSteps(phase: _phase, a: a, b: b),
                const SizedBox(height: 16),
                if (_phase < 2) ...[
                  SurfaceCard(
                    radius: 28,
                    padding: const EdgeInsets.all(20),
                    tint: speaker == Partner.a ? Palette.accent : Palette.plum,
                    child: Column(children: [
                      Row(children: [
                        Avatar(name: speakerName, partner: speaker, size: 50, ring: true),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(speakerName, style: Theme.of(context).textTheme.headlineMedium),
                          Text('$listenerName слушает', style: Theme.of(context).textTheme.bodySmall),
                        ])),
                        Container(width: 40, height: 40, decoration: const BoxDecoration(shape: BoxShape.circle, color: Palette.surfaceAlt), child: Icon(_running ? Icons.graphic_eq_rounded : Icons.pause_rounded, size: 20, color: Palette.accent)),
                      ]),
                      const SizedBox(height: 16),
                      Text(_clock(_seconds), style: const TextStyle(fontFamily: 'Cormorant', fontSize: 60, fontWeight: FontWeight.w700, color: Palette.ink, height: .95, fontFeatures: [FontFeature.tabularFigures()])),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(value: _seconds / 120, minHeight: 5, backgroundColor: Palette.border, valueColor: AlwaysStoppedAnimation(_seconds == 0 ? Palette.ochre : Palette.accent)),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  AiPanel(title: 'Вопрос', child: Text(prompt, style: Theme.of(context).textTheme.bodyLarge)),
                  const SizedBox(height: 12),
                  WarmField(controller: _notes[_phase], hint: 'Коротко о главном', label: 'Заметка', maxLines: 4, minLines: 2, keyboardType: TextInputType.multiline),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: SoftButton(label: _running ? 'Пауза' : 'Старт', icon: _running ? Icons.pause_rounded : Icons.play_arrow_rounded, onTap: _toggleTimer)),
                    const SizedBox(width: 10),
                    Expanded(flex: 2, child: PrimaryButton(label: _phase == 0 ? 'Слово $b' : 'К решению', icon: Icons.arrow_forward_rounded, accent: true, onTap: () => _switchPhase(_phase + 1))),
                  ]),
                ] else ...[
                  for (var i = 0; i < sols.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SurfaceCard(
                        radius: 22,
                        padding: const EdgeInsets.all(14),
                        tint: _selectedSolution == i ? Palette.accent : null,
                        borderColor: _selectedSolution == i ? Palette.accent : Palette.border,
                        onTap: () {
                          setState(() => _selectedSolution = i);
                          _applySolution(i);
                        },
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Icon(_selectedSolution == i ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: _selectedSolution == i ? Palette.accent : Palette.faint),
                          const SizedBox(width: 10),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(sols[i].title, style: Theme.of(context).textTheme.titleMedium),
                            Text(sols[i].text, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                          ])),
                        ]),
                      ),
                    ),
                  WarmField(controller: _decision, hint: 'О чём договорились', label: 'Договорённость', maxLines: 2, minLines: 1, onChanged: (_) => setState(() {})),
                  const SizedBox(height: 12),
                  WarmField(controller: _details, hint: 'Детали', label: 'Как делаем', maxLines: 4, minLines: 3, keyboardType: TextInputType.multiline),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (var i = 0; i < 3; i++) Pill(['Неделя', '2 недели', 'Месяц'][i], icon: Icons.event_available_rounded, selected: _review == i, color: Palette.sage, onTap: () => setState(() => _review = i)),
                  ]),
                  const SizedBox(height: 14),
                  SurfaceCard(
                    radius: 22,
                    padding: const EdgeInsets.all(14),
                    child: Column(children: [
                      _ConfirmRow(name: a, partner: Partner.a, value: _confirmA, onTap: () => setState(() => _confirmA = !_confirmA)),
                      const SizedBox(height: 8),
                      _ConfirmRow(name: b, partner: Partner.b, value: _confirmB, onTap: () => setState(() => _confirmB = !_confirmB)),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(label: 'Сохранить договорённость', icon: Icons.check_rounded, accent: true, onTap: _decision.text.trim().isNotEmpty && _confirmA && _confirmB ? _save : null),
                ],
              ]),
      ),
    );
  }
}

class _TalkSteps extends StatelessWidget {
  const _TalkSteps({required this.phase, required this.a, required this.b});
  final int phase;
  final String a;
  final String b;
  @override
  Widget build(BuildContext context) {
    final labels = ['Говорит $a', 'Говорит $b', 'Решение'];
    return Row(children: [
      for (var i = 0; i < 3; i++)
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == 2 ? 0 : 6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AnimatedContainer(duration: const Duration(milliseconds: 240), height: 4, decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: i <= phase ? Palette.accent : Palette.border)),
              const SizedBox(height: 6),
              Text(labels[i], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Manrope', fontSize: 10.5, fontWeight: i == phase ? FontWeight.w700 : FontWeight.w500, color: i == phase ? Palette.ink : Palette.muted)),
            ]),
          ),
        ),
    ]);
  }
}

class _ConfirmRow extends StatelessWidget {
  const _ConfirmRow({required this.name, required this.partner, required this.value, required this.onTap});
  final String name;
  final Partner partner;
  final bool value;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        scale: .98,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: value ? Palette.sageSoft : Palette.surfaceAlt, border: Border.all(color: value ? Palette.sage : Palette.border)),
          child: Row(children: [
            Avatar(name: name, partner: partner, size: 32, ring: value),
            const SizedBox(width: 9),
            Expanded(child: Text('$name согласен(на)', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.ink, fontWeight: FontWeight.w600))),
            Icon(value ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 22, color: value ? Palette.sage : Palette.faint),
          ]),
        ),
      );
}

class _SavedView extends StatelessWidget {
  const _SavedView({required this.agreement, required this.onHistory, required this.onHome});
  final Agreement agreement;
  final VoidCallback onHistory;
  final VoidCallback onHome;
  @override
  Widget build(BuildContext context) => Column(children: [
        const SizedBox(height: 12),
        const CoupleSceneArt(size: 150, variant: 2),
        const SizedBox(height: 16),
        Text('Договорённость сохранена', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 16),
        SurfaceCard(
          radius: 24,
          padding: const EdgeInsets.all(18),
          tint: Palette.sage,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Pill(agreement.category, selected: true, color: categoryColor(agreement.category), small: true), const Spacer(), Text('Сверка ${fmtDate(agreement.reviewAt)}', style: Theme.of(context).textTheme.bodySmall)]),
            const SizedBox(height: 10),
            Text(agreement.decision, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 23)),
            if (agreement.details.trim().isNotEmpty) ...[const SizedBox(height: 6), Text(agreement.details, style: Theme.of(context).textTheme.bodyMedium)],
          ]),
        ),
        const SizedBox(height: 18),
        PrimaryButton(label: 'В историю', icon: Icons.bookmark_border_rounded, accent: true, onTap: onHistory),
        const SizedBox(height: 10),
        SoftButton(label: 'На главную', icon: Icons.home_rounded, onTap: onHome),
      ]);
}
