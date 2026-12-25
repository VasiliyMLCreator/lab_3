import 'package:flutter/material.dart';
import '../ai.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'talk.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key, required this.topicId});
  final String topicId;
  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  int _selected = 0;

  Future<void> _generate() async {
    final store = AppScope.read(context);
    if (store.aiBusy) return;
    await store.generateAnalysis(widget.topicId);
    if (!mounted) return;
    setState(() => _selected = 0);
    showToast(context, 'Совместный анализ готов');
  }

  void _startTalk(Topic topic) {
    final store = AppScope.read(context);
    store.startTalk(topic.id);
    Navigator.push(context, MaterialPageRoute(builder: (_) => TalkScreen(topicId: topic.id, initialSolution: _selected)));
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final topic = store.d.topic(widget.topicId);
    if (topic == null) return const SizedBox.shrink();
    final analysis = topic.analysis;
    final stale = isAnalysisStale(topic, store.d);
    return GlassPage(
      title: 'Совместный ИИ-анализ',
      eyebrow: 'Шаг 3 · ${topic.category}',
      trailing: const AiBadge(label: 'ИИ'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(topic.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26)),
          const SizedBox(height: 14),
          if (analysis == null)
            AiPanel(
              title: 'ИИ-анализ',
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Истории, рефлексии и прошлые договорённости — в одной картине.', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 14),
                if (store.aiBusy) const AiThinking(text: 'ИИ анализирует…') else GradientButton(label: 'Запустить', icon: Icons.auto_awesome_rounded, onTap: _generate),
              ]),
            )
          else ...[
            if (stale)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Glass(
                  radius: 24,
                  padding: const EdgeInsets.all(14),
                  gradient: LinearGradient(colors: [Palette.gold.withValues(alpha: .15), Colors.white.withValues(alpha: .5)]),
                  border: Border.all(color: Palette.gold.withValues(alpha: .28)),
                  child: Row(children: [
                    const Icon(Icons.update_rounded, size: 19, color: Palette.gold),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Данные обновились', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.ink))),
                    const SizedBox(width: 8),
                    Pill(store.aiBusy ? 'Обновляю…' : 'Обновить', color: Palette.gold, onTap: store.aiBusy ? null : _generate),
                  ]),
                ),
              ),
            Glass(
              radius: 32,
              padding: const EdgeInsets.all(20),
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Palette.lilac.withValues(alpha: .18), Colors.white.withValues(alpha: .55), Palette.coral.withValues(alpha: .10)]),
              border: Border.all(color: Palette.lilac.withValues(alpha: .25)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  HarmonyRing(value: analysis.harmony, size: 112),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const AiBadge(label: 'совместный анализ'),
                    const SizedBox(height: 10),
                    Text(analysis.harmony >= 80 ? 'Крепкая опора' : analysis.harmony >= 65 ? 'Вы слышите друг друга' : 'Вы на пути', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24)),
                    const SizedBox(height: 6),
                    Text('Обновлено ${fmtRelative(analysis.createdAt)}', style: Theme.of(context).textTheme.bodySmall),
                  ])),
                ]),
                const SizedBox(height: 16),
                Text(analysis.summary, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Palette.ink, height: 1.58)),
                const SizedBox(height: 14),
                Wrap(spacing: 7, runSpacing: 7, children: [for (final s in analysis.sources) Pill(s, icon: Icons.check_rounded, color: Palette.mint, small: true)]),
              ]),
            ),
            const SizedBox(height: 24),
            const SectionHeader(eyebrow: 'Созвучие', title: 'Общее'),
            const SizedBox(height: 12),
            Glass(
              radius: 28,
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                for (var i = 0; i < analysis.common.length; i++) _Bullet(text: analysis.common[i], last: i == analysis.common.length - 1),
              ]),
            ),
            const SizedBox(height: 24),
            const SectionHeader(eyebrow: 'Причины', title: 'Разногласия'),
            const SizedBox(height: 12),
            for (var i = 0; i < analysis.causes.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Glass(
                  radius: 26,
                  padding: const EdgeInsets.all(17),
                  gradient: LinearGradient(colors: [Palette.coral.withValues(alpha: .10), Colors.white.withValues(alpha: .5)]),
                  border: Border.all(color: Palette.coral.withValues(alpha: .18)),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(width: 32, height: 32, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: Palette.coral.withValues(alpha: .18), border: Border.all(color: Palette.coral.withValues(alpha: .35))), child: Text('0${i + 1}', style: const TextStyle(fontFamily: 'Manrope', fontSize: 11, fontWeight: FontWeight.w800, color: Palette.peach))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(analysis.causes[i].title, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 5),
                      Text(analysis.causes[i].text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.52)),
                    ])),
                  ]),
                ),
              ),
            const SizedBox(height: 14),
            const SectionHeader(eyebrow: 'Решения', title: 'Варианты'),
            const SizedBox(height: 12),
            for (var i = 0; i < analysis.solutions.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SolutionCard(solution: analysis.solutions[i], index: i, selected: _selected == i, a: store.d.a.name, b: store.d.b.name, onTap: () => setState(() => _selected = i)),
              ),
            const SizedBox(height: 14),
            const SectionHeader(eyebrow: 'Разговор', title: 'Вопросы'),
            const SizedBox(height: 12),
            Glass(
              radius: 28,
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                for (var i = 0; i < analysis.questions.length; i++)
                  Padding(
                    padding: EdgeInsets.only(bottom: i == analysis.questions.length - 1 ? 0 : 14),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${i + 1}', style: const TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w800, color: Palette.peach, height: 1.4)),
                      const SizedBox(width: 10),
                      Expanded(child: Text(analysis.questions[i], style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Palette.ink, height: 1.5))),
                    ]),
                  ),
              ]),
            ),
            const SizedBox(height: 22),
            if (store.aiBusy) Padding(padding: const EdgeInsets.only(bottom: 12), child: AiPanel(title: 'Обновляю анализ', child: AiThinking(text: store.aiStatus.isEmpty ? 'ИИ думает…' : store.aiStatus))),
            GradientButton(label: 'Начать разговор', icon: Icons.record_voice_over_rounded, onTap: () => _startTalk(topic)),
          ],
        ]),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text, this.last = false});
  final String text;
  final bool last;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 26, height: 26, decoration: BoxDecoration(shape: BoxShape.circle, color: Palette.mint.withValues(alpha: .14), border: Border.all(color: Palette.mint.withValues(alpha: .28))), child: const Icon(Icons.favorite_rounded, size: 12, color: Palette.mint)),
          const SizedBox(width: 11),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Palette.ink, height: 1.52))),
        ]),
      );
}

class _SolutionCard extends StatelessWidget {
  const _SolutionCard({required this.solution, required this.index, required this.selected, required this.a, required this.b, required this.onTap});
  final Solution solution;
  final int index;
  final bool selected;
  final String a;
  final String b;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Glass(
        radius: 28,
        padding: const EdgeInsets.all(17),
        onTap: onTap,
        gradient: selected ? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Palette.peach.withValues(alpha: .20), Palette.coral.withValues(alpha: .08), Colors.white.withValues(alpha: .5)]) : null,
        border: Border.all(color: selected ? Palette.peach.withValues(alpha: .55) : Palette.ink.withValues(alpha: .08)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 28, height: 28, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? Palette.peach : Colors.white.withValues(alpha: .6)), child: Text('${index + 1}', style: TextStyle(fontFamily: 'Manrope', fontSize: 12, fontWeight: FontWeight.w800, color: selected ? Palette.dark : Palette.muted))),
            const SizedBox(width: 10),
            Expanded(child: Text(solution.title, style: Theme.of(context).textTheme.titleMedium)),
            Icon(selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 21, color: selected ? Palette.peach : Palette.faint),
          ]),
          const SizedBox(height: 10),
          Text(solution.text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.52)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _ForWhom(name: a, text: solution.forA, color: Palette.coral)),
            const SizedBox(width: 8),
            Expanded(child: _ForWhom(name: b, text: solution.forB, color: Palette.lilac)),
          ]),
        ]),
      );
}

class _ForWhom extends StatelessWidget {
  const _ForWhom({required this.name, required this.text, required this.color});
  final String name;
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: color.withValues(alpha: .09), border: Border.all(color: color.withValues(alpha: .18))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name.toUpperCase(), style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontSize: 9.5, letterSpacing: 1.1)),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontFamily: 'Manrope', fontSize: 11.5, height: 1.35, fontWeight: FontWeight.w500, color: Palette.muted)),
        ]),
      );
}
