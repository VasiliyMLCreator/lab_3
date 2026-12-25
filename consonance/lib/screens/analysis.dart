import 'package:flutter/material.dart';
import '../ai.dart';
import '../art.dart';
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
    return PageFrame(
      title: 'ИИ-анализ',
      trailing: const AiBadge(label: 'Созвучие'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(topic.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 25)),
          const SizedBox(height: 14),
          if (analysis == null)
            AiPanel(
              title: 'Готово к анализу',
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Сопоставим истории, рефлексии и прошлые договорённости.', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 14),
                if (store.aiBusy) const AiThinking(text: 'Анализирую…') else PrimaryButton(label: 'Запустить анализ', icon: Icons.auto_awesome_rounded, accent: true, onTap: _generate),
              ]),
            )
          else ...[
            if (stale)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SurfaceCard(
                  radius: 20,
                  elevated: false,
                  tint: Palette.ochre,
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    const Icon(Icons.update_rounded, size: 18, color: Palette.ochre),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Данные обновились', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.ink))),
                    Pill(store.aiBusy ? '…' : 'Обновить', color: Palette.ochre, selected: true, small: true, onTap: store.aiBusy ? null : _generate),
                  ]),
                ),
              ),
            SurfaceCard(
              radius: 28,
              padding: const EdgeInsets.all(18),
              tint: Palette.accent,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  HarmonyVisual(value: analysis.harmony, size: 100),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const AiBadge(label: 'Анализ пары'),
                    const SizedBox(height: 8),
                    Text(analysis.harmony >= 80 ? 'Крепкая опора' : analysis.harmony >= 65 ? 'Вы слышите друг друга' : 'Вы на пути', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 23)),
                    const SizedBox(height: 4),
                    Text('Обновлено ${fmtRelative(analysis.createdAt)}', style: Theme.of(context).textTheme.bodySmall),
                  ])),
                ]),
                const SizedBox(height: 14),
                Text(analysis.summary, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 12),
                Wrap(spacing: 6, runSpacing: 6, children: [for (final s in analysis.sources) Pill(s, icon: Icons.check_rounded, color: Palette.sage, small: true)]),
              ]),
            ),
            const SizedBox(height: 22),
            const SectionHeader(title: 'Точки созвучия'),
            const SizedBox(height: 10),
            SurfaceCard(
              radius: 24,
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                for (var i = 0; i < analysis.common.length; i++) _Bullet(text: analysis.common[i], last: i == analysis.common.length - 1),
              ]),
            ),
            const SizedBox(height: 22),
            const SectionHeader(title: 'Причины разногласий'),
            const SizedBox(height: 10),
            for (var i = 0; i < analysis.causes.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SurfaceCard(
                  radius: 22,
                  padding: const EdgeInsets.all(16),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(width: 28, height: 28, alignment: Alignment.center, decoration: const BoxDecoration(shape: BoxShape.circle, color: Palette.accentSoft), child: Text('${i + 1}', style: const TextStyle(fontFamily: 'Manrope', fontSize: 12, fontWeight: FontWeight.w800, color: Palette.accentDark))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(analysis.causes[i].title, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(analysis.causes[i].text, style: Theme.of(context).textTheme.bodyMedium),
                    ])),
                  ]),
                ),
              ),
            const SizedBox(height: 12),
            const SectionHeader(title: 'Варианты решений'),
            const SizedBox(height: 10),
            for (var i = 0; i < analysis.solutions.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SolutionCard(solution: analysis.solutions[i], index: i, selected: _selected == i, a: store.d.a.name, b: store.d.b.name, onTap: () => setState(() => _selected = i)),
              ),
            const SizedBox(height: 12),
            const SectionHeader(title: 'Вопросы к разговору'),
            const SizedBox(height: 10),
            SurfaceCard(
              radius: 24,
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                for (var i = 0; i < analysis.questions.length; i++)
                  Padding(
                    padding: EdgeInsets.only(bottom: i == analysis.questions.length - 1 ? 0 : 12),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${i + 1}.', style: const TextStyle(fontFamily: 'Cormorant', fontSize: 18, fontWeight: FontWeight.w700, color: Palette.accentDark, height: 1.2)),
                      const SizedBox(width: 10),
                      Expanded(child: Text(analysis.questions[i], style: Theme.of(context).textTheme.bodyLarge)),
                    ]),
                  ),
              ]),
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Начать живой разговор', icon: Icons.record_voice_over_outlined, accent: true, onTap: () => _startTalk(topic)),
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
        padding: EdgeInsets.only(bottom: last ? 0 : 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 24, height: 24, decoration: const BoxDecoration(shape: BoxShape.circle, color: Palette.sageSoft), child: const Icon(Icons.check_rounded, size: 13, color: Palette.sage)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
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
  Widget build(BuildContext context) => SurfaceCard(
        radius: 24,
        padding: const EdgeInsets.all(16),
        tint: selected ? Palette.accent : null,
        borderColor: selected ? Palette.accent : Palette.border,
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 26, height: 26, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? Palette.accent : Palette.surfaceAlt), child: Text('${index + 1}', style: TextStyle(fontFamily: 'Manrope', fontSize: 12, fontWeight: FontWeight.w800, color: selected ? Palette.surface : Palette.muted))),
            const SizedBox(width: 10),
            Expanded(child: Text(solution.title, style: Theme.of(context).textTheme.titleMedium)),
            Icon(selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: selected ? Palette.accent : Palette.faint),
          ]),
          const SizedBox(height: 8),
          Text(solution.text, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _ForWhom(name: a, text: solution.forA, color: Palette.accent, bg: Palette.accentSoft)),
            const SizedBox(width: 8),
            Expanded(child: _ForWhom(name: b, text: solution.forB, color: Palette.plum, bg: Palette.plumSoft)),
          ]),
        ]),
      );
}

class _ForWhom extends StatelessWidget {
  const _ForWhom({required this.name, required this.text, required this.color, required this.bg});
  final String name;
  final String text;
  final Color color;
  final Color bg;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: bg.withValues(alpha: 0.65)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: TextStyle(fontFamily: 'Manrope', fontSize: 11, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 3),
          Text(text, style: const TextStyle(fontFamily: 'Manrope', fontSize: 11.5, height: 1.35, color: Palette.ink)),
        ]),
      );
}
