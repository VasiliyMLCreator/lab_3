import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
            Solution('Один эксперимент на неделю', 'Выберите один маленький шаг, который учитывает обе потребности, и проверьте его 7 дней. Через неделю обсудите, что сработало.', 'Видимый результат и вклад.', 'Свобода пробовать без жёстких обязательств.'),
            Solution('Я-сообщение и пауза по договорённости', 'В напряжённый момент каждый может взять паузу, но называет время возвращения. Затем говорит от себя: «Когда..., я чувствую..., мне важно...».', 'Больше ясности и меньше догадок.', 'Больше воздуха и меньше давления.'),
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

  void _selectSolution(int i) {
    setState(() => _selectedSolution = i);
    _applySolution(i);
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
    final analysis = topic.analysis;
    final questions = analysis?.questions ?? const ['Что для тебя самое важное в этой теме?', 'Что тебе нужно от партнёра, чтобы чувствовать опору?', 'Какой маленький эксперимент мы готовы попробовать?'];
    final speaker = _phase == 0 ? Partner.a : Partner.b;
    final speakerName = _phase == 0 ? a : b;
    final listenerName = _phase == 0 ? b : a;
    final prompt = _phase < questions.length ? questions[_phase] : questions.last;
    return GlassPage(
      title: 'Живой разговор',
      eyebrow: 'Шаг 4 · ${topic.category}',
      trailing: Pill(_phase == 3 ? 'сохранено' : '${_phase + 1} из 3', selected: true, color: _phase == 3 ? Palette.mint : Palette.peach, small: true),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        child: _phase == 3 && _saved != null
            ? _SavedView(agreement: _saved!, onHistory: () => _go(2), onHome: () => _go(0))
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(topic.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26)),
                const SizedBox(height: 6),
                Text('Говорите по очереди и слушайте до конца. Задача — понять, а не победить.', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 16),
                _TalkSteps(phase: _phase, a: a, b: b),
                const SizedBox(height: 18),
                if (_phase < 2) ...[
                  Glass(
                    radius: 32,
                    padding: const EdgeInsets.all(20),
                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [(speaker == Partner.a ? Palette.coral : Palette.lilac).withValues(alpha: .20), Colors.white.withValues(alpha: .55), Palette.peach.withValues(alpha: .08)]),
                    border: Border.all(color: (speaker == Partner.a ? Palette.coral : Palette.lilac).withValues(alpha: .26)),
                    child: Column(children: [
                      Row(children: [
                        Avatar(name: speakerName, partner: speaker, size: 56, ring: true),
                        const SizedBox(width: 13),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('СЛОВО ЗА', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Palette.peach)),
                          const SizedBox(height: 3),
                          Text(speakerName, style: Theme.of(context).textTheme.headlineMedium),
                          const SizedBox(height: 2),
                          Text('$listenerName слушает', style: Theme.of(context).textTheme.bodySmall),
                        ])),
                        Container(width: 42, height: 42, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .6), border: Border.all(color: Palette.ink.withValues(alpha: .07))), child: Icon(_running ? Icons.graphic_eq_rounded : Icons.pause_rounded, size: 20, color: Palette.peach)),
                      ]),
                      const SizedBox(height: 18),
                      Text(_clock(_seconds), style: const TextStyle(fontFamily: 'Manrope', fontSize: 56, fontWeight: FontWeight.w800, color: Palette.ink, height: .95, letterSpacing: -1.5, fontFeatures: [FontFeature.tabularFigures()])),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(value: _seconds / 120, minHeight: 5, backgroundColor: Palette.ink.withValues(alpha: .07), valueColor: AlwaysStoppedAnimation(_seconds == 0 ? Palette.gold : Palette.peach)),
                      ),
                      const SizedBox(height: 8),
                      Text(_seconds == 0 ? 'Время вышло' : '2 минуты', style: Theme.of(context).textTheme.bodySmall),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  AiPanel(
                    title: 'Вопрос',
                    trailing: const AiBadge(label: 'подсказка'),
                    child: Text(prompt, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5)),
                  ),
                  const SizedBox(height: 14),
                  GlassField(controller: _notes[_phase], hint: 'Коротко о главном', label: 'Заметки', maxLines: 4, minLines: 3, keyboardType: TextInputType.multiline),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: GlassButton(label: _running ? 'Пауза' : (_seconds == 0 ? 'Заново' : 'Продолжить'), icon: _running ? Icons.pause_rounded : Icons.play_arrow_rounded, onTap: _toggleTimer)),
                    const SizedBox(width: 10),
                    Expanded(flex: 2, child: GradientButton(label: _phase == 0 ? 'Передать слово' : 'К решению', icon: Icons.arrow_forward_rounded, onTap: () => _switchPhase(_phase + 1))),
                  ]),
                ] else ...[
                  const SizedBox(height: 2),
                  for (var i = 0; i < sols.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Glass(
                        radius: 24,
                        padding: const EdgeInsets.all(15),
                        onTap: () => _selectSolution(i),
                        gradient: _selectedSolution == i ? LinearGradient(colors: [Palette.peach.withValues(alpha: .18), Palette.coral.withValues(alpha: .07)]) : null,
                        border: Border.all(color: _selectedSolution == i ? Palette.peach.withValues(alpha: .55) : Palette.ink.withValues(alpha: .08)),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Icon(_selectedSolution == i ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: _selectedSolution == i ? Palette.peach : Palette.faint),
                          const SizedBox(width: 10),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(sols[i].title, style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(sols[i].text, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.muted, height: 1.45)),
                          ])),
                        ]),
                      ),
                    ),
                  const SizedBox(height: 6),
                  GlassField(controller: _decision, hint: 'О чём договорились', label: 'Договорённость', maxLines: 2, minLines: 1, onChanged: (_) => setState(() {})),
                  const SizedBox(height: 14),
                  GlassField(controller: _details, hint: 'Что и когда делаем', label: 'Детали', maxLines: 5, minLines: 4, keyboardType: TextInputType.multiline),
                  const SizedBox(height: 14),
                  Text('СВЕРКА', style: Theme.of(context).textTheme.labelSmall),
                  const SizedBox(height: 9),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (var i = 0; i < 3; i++) Pill(['Через неделю', 'Через 2 недели', 'Через месяц'][i], icon: Icons.event_available_rounded, selected: _review == i, color: Palette.mint, onTap: () => setState(() => _review = i)),
                  ]),
                  const SizedBox(height: 16),
                  Glass(
                    radius: 26,
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [const Icon(Icons.handshake_rounded, size: 18, color: Palette.mint), const SizedBox(width: 8), Text('Согласие', style: Theme.of(context).textTheme.titleMedium)]),
                      const SizedBox(height: 10),
                      _ConfirmRow(name: a, partner: Partner.a, value: _confirmA, onTap: () => setState(() => _confirmA = !_confirmA)),
                      const SizedBox(height: 8),
                      _ConfirmRow(name: b, partner: Partner.b, value: _confirmB, onTap: () => setState(() => _confirmB = !_confirmB)),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  GradientButton(label: 'Сохранить', icon: Icons.favorite_rounded, onTap: _decision.text.trim().isNotEmpty && _confirmA && _confirmB ? _save : null),
                  if (!(_confirmA && _confirmB)) Padding(padding: const EdgeInsets.only(top: 9), child: Center(child: Text('Нужно согласие обоих', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.gold)))),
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
              AnimatedContainer(duration: const Duration(milliseconds: 300), height: 4, decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: i <= phase ? Palette.peach : Palette.ink.withValues(alpha: .07))),
              const SizedBox(height: 7),
              Text(labels[i], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Manrope', fontSize: 10, fontWeight: i == phase ? FontWeight.w800 : FontWeight.w600, color: i == phase ? Palette.ink : (i < phase ? Palette.coral : Palette.faint))),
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
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: value ? Palette.mint.withValues(alpha: .12) : Colors.white.withValues(alpha: .5), border: Border.all(color: value ? Palette.mint.withValues(alpha: .4) : Palette.ink.withValues(alpha: .07))),
          child: Row(children: [
            Avatar(name: name, partner: partner, size: 32, ring: value),
            const SizedBox(width: 9),
            Expanded(child: Text('$name подтверждает договорённость', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.ink, fontWeight: FontWeight.w600))),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(shape: BoxShape.circle, color: value ? Palette.mint : Colors.transparent, border: Border.all(color: value ? Palette.mint : Palette.ink.withValues(alpha: .18), width: 1.5)),
              child: value ? const Icon(Icons.check_rounded, size: 15, color: Palette.dark) : null,
            ),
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
        const SizedBox(height: 18),
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [Palette.mint, Palette.peach], begin: Alignment.topLeft, end: Alignment.bottomRight), boxShadow: [BoxShadow(color: Palette.mint.withValues(alpha: .35), blurRadius: 34, offset: const Offset(0, 12))]),
          child: const Icon(Icons.check_rounded, size: 46, color: Palette.dark),
        ),
        const SizedBox(height: 22),
        Text('Готово', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text('Договорённость — в истории пары.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 20),
        Glass(
          radius: 28,
          padding: const EdgeInsets.all(18),
          gradient: LinearGradient(colors: [Palette.mint.withValues(alpha: .14), Colors.white.withValues(alpha: .55)]),
          border: Border.all(color: Palette.mint.withValues(alpha: .24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Pill(agreement.category, selected: true, color: categoryColor(agreement.category), small: true), const Spacer(), Text('Сверка ${fmtDate(agreement.reviewAt)}', style: Theme.of(context).textTheme.bodySmall)]),
            const SizedBox(height: 12),
            Text(agreement.decision, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 25)),
            if (agreement.details.trim().isNotEmpty) ...[const SizedBox(height: 8), Text(agreement.details, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5))],
            const SizedBox(height: 12),
            Row(children: [const Icon(Icons.verified_rounded, size: 16, color: Palette.mint), const SizedBox(width: 6), Text('Подтверждено обоими', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.mint))]),
          ]),
        ),
        const SizedBox(height: 20),
        GradientButton(label: 'В историю', icon: Icons.favorite_rounded, onTap: onHistory),
        const SizedBox(height: 10),
        GlassButton(label: 'На главную', icon: Icons.home_rounded, onTap: onHome),
      ]);
}
