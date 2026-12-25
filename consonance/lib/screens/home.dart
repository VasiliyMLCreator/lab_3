import 'package:flutter/material.dart';
import '../art.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'analysis.dart';
import 'profile.dart';
import 'reflection.dart';
import 'talk.dart';
import 'topics.dart';
import 'workspace.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openTopic(BuildContext context, Topic t) {
    final page = switch (t.stage) {
      TopicStage.base => TopicWorkspaceScreen(topicId: t.id),
      TopicStage.reflection => ReflectionScreen(topicId: t.id),
      TopicStage.analysis => AnalysisScreen(topicId: t.id),
      TopicStage.talk => TalkScreen(topicId: t.id),
      TopicStage.done => TopicWorkspaceScreen(topicId: t.id),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final d = store.d;
    final active = d.activeTopic;
    final agreements = store.sortedAgreements;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('Привет, ${store.me.name}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.headlineLarge)),
            const SizedBox(width: 10),
            Pressable(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(partner: store.active))),
              child: SurfaceCard(
                radius: 999,
                elevated: false,
                padding: const EdgeInsets.fromLTRB(5, 5, 11, 5),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Avatar(name: store.me.name, partner: store.active, size: 28),
                  const SizedBox(width: 7),
                  Text('Мой профиль', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Palette.ink)),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          _PulseCard(harmony: store.harmony, active: active),
          if (!store.me.ready) ...[
            const SizedBox(height: 12),
            SurfaceCard(
              radius: 22,
              tint: Palette.accent,
              padding: const EdgeInsets.all(14),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(partner: store.active))),
              child: Row(children: [
                const SparkMark(size: 20),
                const SizedBox(width: 11),
                Expanded(child: Text('Расскажите ИИ о себе', style: Theme.of(context).textTheme.titleMedium)),
                const Pill('Начать', selected: true, small: true),
              ]),
            ),
          ],
          if (!d.partnerJoined) ...[
            const SizedBox(height: 10),
            SurfaceCard(
              radius: 22,
              elevated: false,
              color: Palette.surfaceAlt,
              padding: const EdgeInsets.all(14),
              onTap: () => showSyncSheet(context),
              child: Row(children: [
                const Icon(Icons.link_rounded, size: 19, color: Palette.sage),
                const SizedBox(width: 10),
                Expanded(child: Text('Код пары: ${d.coupleCode}', style: Theme.of(context).textTheme.titleMedium)),
                const Pill('Пригласить', color: Palette.sage, selected: true, small: true),
              ]),
            ),
          ],
          const SizedBox(height: 22),
          SectionHeader(
            title: active == null ? 'Начать разговор' : 'Сейчас',
            trailing: Pill('+ Тема', selected: true, small: true, onTap: () => showNewTopicSheet(context)),
          ),
          const SizedBox(height: 12),
          if (active == null) _EmptyTopicCard(onTap: () => showNewTopicSheet(context)) else _ActiveTopicCard(topic: active, onTap: () => _openTopic(context, active)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _QuickTile(icon: Icons.auto_stories_outlined, title: 'О себе', subtitle: store.me.ready ? 'Готово' : 'Заполнить', color: Palette.accent, tint: Palette.accentSoft, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(partner: store.active))))),
            const SizedBox(width: 10),
            Expanded(child: _QuickTile(icon: Icons.chat_bubble_outline_rounded, title: 'Темы', subtitle: '${d.topics.length}', color: Palette.plum, tint: Palette.plumSoft, onTap: () => store.goTab(1))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _QuickTile(icon: Icons.bookmark_border_rounded, title: 'История', subtitle: '${agreements.length}', color: Palette.sage, tint: Palette.sageSoft, onTap: () => store.goTab(2))),
            const SizedBox(width: 10),
            Expanded(child: _QuickTile(icon: Icons.sync_rounded, title: 'Устройства', subtitle: d.coupleCode, color: Palette.ochre, tint: Palette.ochreSoft, onTap: () => showSyncSheet(context))),
          ]),
          if (agreements.isNotEmpty) ...[
            const SizedBox(height: 22),
            SectionHeader(
              title: 'Договорённости',
              trailing: Pressable(onTap: () => store.goTab(2), child: const Text('Все', style: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w700, color: Palette.accentDark))),
            ),
            const SizedBox(height: 10),
            for (final a in agreements.take(2)) Padding(padding: const EdgeInsets.only(bottom: 10), child: _AgreementPreview(agreement: a, onTap: () => store.goTab(2))),
          ],
        ]),
      ),
    );
  }
}

class _PulseCard extends StatelessWidget {
  const _PulseCard({required this.harmony, this.active});
  final int harmony;
  final Topic? active;

  @override
  Widget build(BuildContext context) {
    final title = harmony >= 80 ? 'Вы на одной волне' : (harmony >= 65 ? 'Есть общая опора' : 'Путь навстречу');
    final full = active?.analysis?.common.first;
    final summary = full == null ? 'Заполните истории для анализа' : '${full.split('. ').first}.';
    return SurfaceCard(
      radius: 28,
      padding: const EdgeInsets.all(18),
      tint: Palette.accent,
      child: Row(children: [
        HarmonyVisual(value: harmony, size: 96),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const AiBadge(label: 'Пульс пары'),
            const SizedBox(height: 8),
            Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 23)),
            const SizedBox(height: 4),
            Text(summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ]),
    );
  }
}

class _ActiveTopicCard extends StatelessWidget {
  const _ActiveTopicCard({required this.topic, required this.onTap});
  final Topic topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = categoryColor(topic.category);
    final cta = switch (topic.stage) {
      TopicStage.base => 'Открыть тему',
      TopicStage.reflection => 'К рефлексии',
      TopicStage.analysis => 'Открыть ИИ-анализ',
      TopicStage.talk => 'К разговору',
      TopicStage.done => 'Итог',
    };
    return SurfaceCard(
      radius: 26,
      padding: const EdgeInsets.all(18),
      tint: c,
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Pill(topic.category, selected: true, color: c, small: true),
          const SizedBox(width: 6),
          if (topic.agreedAt != null) Pill(fmtWhen(topic.agreedAt!), icon: Icons.schedule_rounded, color: topic.timeConfirmed ? Palette.sage : Palette.ochre, small: true),
          const Spacer(),
          const Icon(Icons.arrow_outward_rounded, size: 18, color: Palette.muted),
        ]),
        const SizedBox(height: 12),
        Text(topic.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24)),
        const SizedBox(height: 14),
        FlowRail(stage: topic.stage),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: Text(cta, style: const TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w700, color: Palette.ink))),
          const Icon(Icons.arrow_forward_rounded, size: 17, color: Palette.ink),
        ]),
      ]),
    );
  }
}

class _EmptyTopicCard extends StatelessWidget {
  const _EmptyTopicCard({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SurfaceCard(
        radius: 26,
        padding: const EdgeInsets.all(18),
        onTap: onTap,
        child: Row(children: [
          const SparkMark(size: 26),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Новая тема', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 22)),
            Text('Обсудить важное бережно', style: Theme.of(context).textTheme.bodySmall),
          ])),
          Container(width: 40, height: 40, decoration: const BoxDecoration(shape: BoxShape.circle, color: Palette.ink), child: const Icon(Icons.add_rounded, color: Palette.surface, size: 21)),
        ]),
      );
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.icon, required this.title, required this.subtitle, required this.color, required this.tint, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        radius: 22,
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 34, height: 34, decoration: BoxDecoration(shape: BoxShape.circle, color: tint), child: Icon(icon, size: 17, color: color)),
            const Spacer(),
            const Icon(Icons.arrow_outward_rounded, size: 16, color: Palette.faint),
          ]),
          const SizedBox(height: 12),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
          Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
        ]),
      );
}

class _AgreementPreview extends StatelessWidget {
  const _AgreementPreview({required this.agreement, required this.onTap});
  final Agreement agreement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = agreement.status == AgreementStatus.done;
    return SurfaceCard(
      radius: 22,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(children: [
        Container(width: 34, height: 34, decoration: BoxDecoration(shape: BoxShape.circle, color: done ? Palette.sageSoft : Palette.accentSoft), child: Icon(done ? Icons.check_rounded : Icons.autorenew_rounded, size: 17, color: done ? Palette.sage : Palette.accent)),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(agreement.decision, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
          Text(done ? 'Завершена' : 'Сверка ${fmtRelative(agreement.reviewAt)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
        ])),
        const Icon(Icons.chevron_right_rounded, size: 18, color: Palette.faint),
      ]),
    );
  }
}
