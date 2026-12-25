import 'package:flutter/material.dart';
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
    final bothReady = d.a.ready && d.b.ready;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 132),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('Привет, ${store.me.name}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.headlineLarge)),
            const SizedBox(width: 10),
            const RolePill(),
          ]),
          const SizedBox(height: 18),
          _PulseCard(harmony: store.harmony, active: active),
          if (!bothReady) ...[const SizedBox(height: 12), _SetupCard(store: store)],
          const SizedBox(height: 24),
          SectionHeader(
            eyebrow: 'Фокус',
            title: active == null ? 'Свободно' : 'Сейчас',
            trailing: Pressable(
              onTap: () => showNewTopicSheet(context),
              child: Glass(radius: 999, blur: 16, shadow: false, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), border: Border.all(color: Palette.ink.withValues(alpha: .08)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.add_rounded, size: 16, color: Palette.ink), SizedBox(width: 4), Text('Тема', style: TextStyle(fontFamily: 'Manrope', fontSize: 12, fontWeight: FontWeight.w700, color: Palette.ink))])),
            ),
          ),
          const SizedBox(height: 12),
          if (active == null) _EmptyTopicCard(onTap: () => showNewTopicSheet(context)) else _ActiveTopicCard(topic: active, onTap: () => _openTopic(context, active)),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: _QuickTile(icon: Icons.auto_stories_rounded, title: 'О себе', subtitle: store.me.ready ? 'Готово' : 'Заполнить', color: Palette.coral, bg: const Color(0xFFFFE4D8), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(partner: store.active))))),
            const SizedBox(width: 10),
            Expanded(child: _QuickTile(icon: Icons.add_comment_rounded, title: 'Новая тема', subtitle: 'С ИИ', color: Palette.lilac, bg: const Color(0xFFE7E4FA), onTap: () => showNewTopicSheet(context))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _QuickTile(icon: Icons.favorite_rounded, title: 'История', subtitle: '${agreements.length}', color: Palette.mint, bg: const Color(0xFFDDF1EC), onTap: () => store.goTab(2))),
            const SizedBox(width: 10),
            Expanded(child: _QuickTile(icon: Icons.route_rounded, title: 'Путь темы', subtitle: active == null ? 'Начать' : active.stage.shortLabel, color: Palette.rose, bg: const Color(0xFFF9E2E8), onTap: active == null ? () => showNewTopicSheet(context) : () => _openTopic(context, active))),
          ]),
          const SizedBox(height: 24),
          SectionHeader(
            eyebrow: 'Договорённости',
            title: 'Недавние',
            trailing: Pressable(onTap: () => store.goTab(2), child: const Text('Все', style: TextStyle(fontFamily: 'Manrope', fontSize: 12.5, fontWeight: FontWeight.w700, color: Palette.ink))),
          ),
          const SizedBox(height: 12),
          if (agreements.isEmpty)
            _EmptyAgreements()
          else
            for (final a in agreements.take(2)) Padding(padding: const EdgeInsets.only(bottom: 10), child: _AgreementPreview(agreement: a, onTap: () => store.goTab(2))),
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
    final title = harmony >= 80 ? 'Вы слышите друг друга' : (harmony >= 65 ? 'У вас есть общая опора' : 'Вы учитесь слышать друг друга');
    final full = active?.analysis?.common.first;
    final summary = full == null ? 'Заполните истории — и ИИ увидит ваши точки созвучия.' : '${full.split('. ').first}.';
    return Glass(
      radius: 32,
      padding: const EdgeInsets.all(18),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFF9F2), Color(0xFFF2E9DF)]),
      child: Row(children: [
        HarmonyRing(value: harmony, size: 104),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const AiBadge(label: 'пульс пары'),
            const SizedBox(height: 9),
            Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 21)),
            const SizedBox(height: 6),
            Text(summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.45)),
          ]),
        ),
      ]),
    );
  }
}

class _SetupCard extends StatelessWidget {
  const _SetupCard({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) => Glass(
        radius: 26,
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const AiOrb(size: 30), const SizedBox(width: 9), Expanded(child: Text('Знакомство', style: Theme.of(context).textTheme.titleMedium)), const AiBadge(label: '2 истории')]),
          const SizedBox(height: 10),
          for (final p in Partner.values) ...[
            _SetupRow(store: store, partner: p),
            if (p == Partner.a) const SizedBox(height: 8),
          ],
        ]),
      );
}

class _SetupRow extends StatelessWidget {
  const _SetupRow({required this.store, required this.partner});
  final AppStore store;
  final Partner partner;

  @override
  Widget build(BuildContext context) {
    final p = store.profile(partner);
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: Colors.white.withValues(alpha: .55), border: Border.all(color: Palette.ink.withValues(alpha: .06))),
      child: Row(children: [
        Avatar(name: p.name, partner: partner, size: 32, ring: p.ready),
        const SizedBox(width: 9),
        Expanded(child: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.5))),
        if (p.ready)
          const Icon(Icons.check_circle_rounded, size: 18, color: Palette.mint)
        else
          Pill(store.active == partner ? 'Заполнить' : 'Заполнить как ${p.name}', color: Palette.coral, small: true, onTap: () {
            if (store.active != partner) store.setActive(partner);
            Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(partner: partner)));
          }),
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
      TopicStage.base => 'Открыть',
      TopicStage.reflection => 'Рефлексия',
      TopicStage.analysis => 'ИИ-анализ',
      TopicStage.talk => 'Разговор',
      TopicStage.done => 'Итог',
    };
    return Glass(
      radius: 30,
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.withValues(alpha: .14), Colors.white.withValues(alpha: .6)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Pill(topic.category, selected: true, color: c, small: true),
          const SizedBox(width: 8),
          Pill(topic.stage.label, color: Palette.lilac, small: true),
          const Spacer(),
          const Icon(Icons.arrow_outward_rounded, size: 18, color: Palette.muted),
        ]),
        const SizedBox(height: 12),
        Text(topic.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24)),
        const SizedBox(height: 12),
        if (topic.agreedAt != null)
          Row(children: [
            Icon(Icons.schedule_rounded, size: 15, color: topic.timeConfirmed ? Palette.mint : Palette.gold),
            const SizedBox(width: 6),
            Expanded(child: Text(fmtWhen(topic.agreedAt!), style: Theme.of(context).textTheme.bodySmall)),
            if (topic.timeConfirmed) const Icon(Icons.verified_rounded, size: 17, color: Palette.mint),
          ]),
        const SizedBox(height: 14),
        StageRail(stage: topic.stage),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: Text(cta, style: const TextStyle(fontFamily: 'Manrope', fontSize: 12.5, fontWeight: FontWeight.w800, color: Palette.ink))),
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
  Widget build(BuildContext context) => Glass(
        radius: 30,
        padding: const EdgeInsets.all(20),
        child: Row(children: [
          const AiOrb(size: 46),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Новая тема', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 21)),
            const SizedBox(height: 3),
            Text('ИИ поможет подготовиться.', style: Theme.of(context).textTheme.bodySmall),
          ])),
          Pressable(onTap: onTap, child: Container(width: 42, height: 42, decoration: const BoxDecoration(shape: BoxShape.circle, color: Palette.ink), child: const Icon(Icons.add_rounded, color: Colors.white, size: 22))),
        ]),
      );
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.icon, required this.title, required this.subtitle, required this.color, required this.bg, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Glass(
        radius: 26,
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [bg, Color.lerp(bg, Colors.white, .45)!]),
        border: Border.all(color: Colors.white.withValues(alpha: .7)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .7)), child: Icon(icon, size: 18, color: color)),
            const Spacer(),
            const Icon(Icons.arrow_outward_rounded, size: 17, color: Palette.muted),
          ]),
          const SizedBox(height: 14),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Manrope', fontSize: 14.5, fontWeight: FontWeight.w800, color: Palette.ink, letterSpacing: -.2)),
          const SizedBox(height: 2),
          Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Manrope', fontSize: 11.5, fontWeight: FontWeight.w600, color: Palette.muted)),
        ]),
      );
}

class _EmptyAgreements extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Glass(
        radius: 24,
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          const Icon(Icons.favorite_rounded, size: 18, color: Palette.mint),
          const SizedBox(width: 10),
          Expanded(child: Text('Здесь появятся ваши договорённости.', style: Theme.of(context).textTheme.bodySmall)),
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
    return Glass(
      radius: 24,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(children: [
        Container(width: 34, height: 34, decoration: BoxDecoration(shape: BoxShape.circle, color: (done ? Palette.mint : Palette.peach).withValues(alpha: .18)), child: Icon(done ? Icons.check_rounded : Icons.autorenew_rounded, size: 17, color: done ? Palette.mint : Palette.coral)),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(agreement.decision, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.5)),
          const SizedBox(height: 2),
          Text(done ? 'Завершена' : 'Сверка ${fmtRelative(agreement.reviewAt)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
        ])),
        const Icon(Icons.chevron_right_rounded, size: 19, color: Palette.muted),
      ]),
    );
  }
}
