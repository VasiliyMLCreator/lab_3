import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'analysis.dart';
import 'profile.dart';
import 'reflection.dart';
import 'talk.dart';

class TopicWorkspaceScreen extends StatelessWidget {
  const TopicWorkspaceScreen({super.key, required this.topicId});
  final String topicId;

  void _open(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final topic = store.d.topic(topicId);
    if (topic == null) return const SizedBox.shrink();
    final c = categoryColor(topic.category);
    final bothReady = store.d.a.ready && store.d.b.ready;
    final agreement = store.d.agreementFor(topic.id);
    final canStart = bothReady && topic.timeConfirmed;
    return GlassPage(
      title: 'Тема разговора',
      eyebrow: topic.category,
      trailing: Pill(topic.stage.shortLabel, selected: true, color: c, small: true),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Glass(
            radius: 32,
            padding: const EdgeInsets.all(20),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.withValues(alpha: .18), Colors.white.withValues(alpha: .55), Palette.lilac.withValues(alpha: .08)]),
            border: Border.all(color: c.withValues(alpha: .24)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Pill(topic.category, selected: true, color: c, small: true), const Spacer(), const Icon(Icons.more_horiz_rounded, size: 20, color: Palette.muted)]),
              const SizedBox(height: 14),
              Text(topic.title, style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 32)),
              if (topic.note.trim().isNotEmpty) ...[const SizedBox(height: 8), Text(topic.note, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5))],
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: Colors.white.withValues(alpha: .6), border: Border.all(color: Palette.ink.withValues(alpha: .07))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(Icons.schedule_rounded, size: 17, color: topic.timeConfirmed ? Palette.mint : Palette.gold),
                    const SizedBox(width: 8),
                    Expanded(child: Text(topic.agreedAt == null ? 'Время пока не выбрано' : fmtWhen(topic.agreedAt!), style: Theme.of(context).textTheme.titleMedium)),
                    if (topic.timeConfirmed) const Icon(Icons.verified_rounded, size: 19, color: Palette.mint),
                  ]),
                  const SizedBox(height: 6),
                  Text(
                    topic.timeConfirmed
                        ? 'Время согласовано'
                        : topic.confirmed(store.active)
                            ? 'Ждём: ${store.otherName}'
                            : 'Выберите время',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: topic.timeConfirmed ? Palette.mint : Palette.muted),
                  ),
                  if (!topic.timeConfirmed) ...[
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (var i = 0; i < topic.slots.length; i++)
                        Pill('${fmtRelative(topic.slots[i])}, ${fmtTime(topic.slots[i])}', selected: topic.chosenSlot == i, color: Palette.peach, small: true, onTap: () => store.confirmTime(topic.id, i)),
                    ]),
                    const SizedBox(height: 12),
                    if (!topic.confirmed(store.active))
                      GradientButton(label: 'Подтвердить время', icon: Icons.check_rounded, height: 48, onTap: () => store.confirmTime(topic.id, topic.chosenSlot ?? 0))
                    else
                      GlassButton(label: 'Передать телефон партнёру', icon: Icons.swap_horiz_rounded, height: 48, onTap: () => showRoleSheet(context)),
                  ],
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Glass(
            radius: 24,
            padding: const EdgeInsets.all(16),
            child: StageRail(stage: topic.stage),
          ),
          const SizedBox(height: 22),
          const SectionHeader(eyebrow: 'Основа', title: 'Что знает ИИ'),
          const SizedBox(height: 12),
          Glass(
            radius: 28,
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              _BaseRow(partner: Partner.a, profile: store.d.a, onTap: () => _open(context, const ProfileScreen(partner: Partner.a))),
              const SizedBox(height: 10),
              _BaseRow(partner: Partner.b, profile: store.d.b, onTap: () => _open(context, const ProfileScreen(partner: Partner.b))),
            ]),
          ),
          const SizedBox(height: 24),
          if (topic.stage == TopicStage.done && agreement != null) ...[
            const SectionHeader(eyebrow: 'Итог', title: 'Договорённость'),
            const SizedBox(height: 12),
            Glass(
              radius: 28,
              padding: const EdgeInsets.all(18),
              gradient: LinearGradient(colors: [Palette.mint.withValues(alpha: .14), Colors.white.withValues(alpha: .55)]),
              border: Border.all(color: Palette.mint.withValues(alpha: .24)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [const Icon(Icons.handshake_rounded, size: 20, color: Palette.mint), const SizedBox(width: 8), Expanded(child: Text(agreement.decision, style: Theme.of(context).textTheme.titleMedium))]),
                if (agreement.details.trim().isNotEmpty) ...[const SizedBox(height: 8), Text(agreement.details, style: Theme.of(context).textTheme.bodyMedium)],
                const SizedBox(height: 12),
                Row(children: [const Icon(Icons.event_available_rounded, size: 15, color: Palette.muted), const SizedBox(width: 6), Text('Сверка: ${fmtDate(agreement.reviewAt)}', style: Theme.of(context).textTheme.bodySmall)]),
                const SizedBox(height: 14),
                GlassButton(
                  label: 'В историю',
                  icon: Icons.favorite_rounded,
                  accent: Palette.mint,
                  onTap: () {
                    store.goTab(2);
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                ),
              ]),
            ),
          ] else ...[
            if (topic.stage == TopicStage.base && !canStart)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  !bothReady ? 'Нужны обе истории.' : 'Согласуйте время.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.gold),
                ),
              ),
            GradientButton(
              label: switch (topic.stage) {
                TopicStage.base => canStart ? 'К рефлексии' : (!bothReady ? 'Нужны истории' : 'Согласуйте время'),
                TopicStage.reflection => 'Рефлексия',
                TopicStage.analysis => 'ИИ-анализ',
                TopicStage.talk => 'Разговор',
                TopicStage.done => 'В историю',
              },
              icon: switch (topic.stage) {
                TopicStage.base => Icons.arrow_forward_rounded,
                TopicStage.reflection => Icons.psychology_alt_rounded,
                TopicStage.analysis => Icons.auto_awesome_rounded,
                TopicStage.talk => Icons.record_voice_over_rounded,
                TopicStage.done => Icons.favorite_rounded,
              },
              onTap: switch (topic.stage) {
                TopicStage.base => canStart
                    ? () {
                        store.setStage(topic.id, TopicStage.reflection);
                        _open(context, ReflectionScreen(topicId: topic.id));
                      }
                    : null,
                TopicStage.reflection => () => _open(context, ReflectionScreen(topicId: topic.id)),
                TopicStage.analysis => () => _open(context, AnalysisScreen(topicId: topic.id)),
                TopicStage.talk => () => _open(context, TalkScreen(topicId: topic.id)),
                TopicStage.done => () {
                    store.goTab(2);
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
              },
            ),
          ],
        ]),
      ),
    );
  }
}

class _BaseRow extends StatelessWidget {
  const _BaseRow({required this.partner, required this.profile, required this.onTap});
  final Partner partner;
  final Profile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tags = [...profile.values.take(1), ...profile.needs.take(1)];
    return Pressable(
      onTap: onTap,
      scale: .985,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: Colors.white.withValues(alpha: .55), border: Border.all(color: Palette.ink.withValues(alpha: .07))),
        child: Row(children: [
          Avatar(name: profile.name, partner: partner, size: 42, ring: true),
          const SizedBox(width: 11),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(profile.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium)),
                const SizedBox(width: 6),
                Icon(profile.ready ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 15, color: profile.ready ? Palette.mint : Palette.gold),
              ]),
              const SizedBox(height: 3),
              Text(profile.ready ? (tags.isEmpty ? 'История заполнена' : tags.join(' · ')) : 'История ждёт знакомства', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
          const Icon(Icons.chevron_right_rounded, size: 20, color: Palette.muted),
        ]),
      ),
    );
  }
}
