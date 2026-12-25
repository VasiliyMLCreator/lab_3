import 'package:flutter/material.dart';
import '../art.dart';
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
    return PageFrame(
      title: 'Тема',
      trailing: Pill(topic.stage.shortLabel, selected: true, color: c, small: true),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SurfaceCard(
            radius: 28,
            padding: const EdgeInsets.all(18),
            tint: c,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Pill(topic.category, selected: true, color: c, small: true),
              const SizedBox(height: 12),
              Text(topic.title, style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 28)),
              if (topic.note.trim().isNotEmpty) ...[const SizedBox(height: 8), Text(topic.note, maxLines: 3, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium)],
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: Palette.surfaceAlt, border: Border.all(color: Palette.border)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(Icons.schedule_rounded, size: 16, color: topic.timeConfirmed ? Palette.sage : Palette.ochre),
                    const SizedBox(width: 8),
                    Expanded(child: Text(topic.agreedAt == null ? 'Время не выбрано' : fmtWhen(topic.agreedAt!), style: Theme.of(context).textTheme.titleMedium)),
                    if (topic.timeConfirmed) const Icon(Icons.verified_rounded, size: 18, color: Palette.sage),
                  ]),
                  const SizedBox(height: 4),
                  Text(
                    topic.timeConfirmed ? 'Согласовано обоими' : (topic.confirmed(store.active) ? 'Ждём ${store.otherName}' : 'Выберите удобное время'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: topic.timeConfirmed ? Palette.sage : Palette.muted),
                  ),
                  if (!topic.timeConfirmed) ...[
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (var i = 0; i < topic.slots.length; i++)
                        Pill('${fmtRelative(topic.slots[i])}, ${fmtTime(topic.slots[i])}', selected: topic.chosenSlot == i, small: true, onTap: () => store.confirmTime(topic.id, i)),
                    ]),
                    const SizedBox(height: 10),
                    if (!topic.confirmed(store.active))
                      PrimaryButton(label: 'Подтвердить время', icon: Icons.check_rounded, height: 46, accent: true, onTap: () => store.confirmTime(topic.id, topic.chosenSlot ?? 0))
                    else
                      SoftButton(label: 'Отправить партнёру', icon: Icons.sync_rounded, height: 46, onTap: () => showSyncSheet(context)),
                  ],
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          SurfaceCard(radius: 22, padding: const EdgeInsets.all(16), child: FlowRail(stage: topic.stage)),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Общая основа'),
          const SizedBox(height: 10),
          SurfaceCard(
            radius: 24,
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              _BaseRow(partner: Partner.a, profile: store.d.a, isMe: store.active == Partner.a, onTap: () => _open(context, const ProfileScreen(partner: Partner.a))),
              const SizedBox(height: 8),
              _BaseRow(partner: Partner.b, profile: store.d.b, isMe: store.active == Partner.b, onTap: () => _open(context, const ProfileScreen(partner: Partner.b))),
            ]),
          ),
          const SizedBox(height: 20),
          if (topic.stage == TopicStage.done && agreement != null) ...[
            const SectionHeader(title: 'Договорённость'),
            const SizedBox(height: 10),
            SurfaceCard(
              radius: 24,
              padding: const EdgeInsets.all(18),
              tint: Palette.sage,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [const Icon(Icons.handshake_rounded, size: 19, color: Palette.sage), const SizedBox(width: 8), Expanded(child: Text(agreement.decision, style: Theme.of(context).textTheme.titleMedium))]),
                if (agreement.details.trim().isNotEmpty) ...[const SizedBox(height: 8), Text(agreement.details, style: Theme.of(context).textTheme.bodyMedium)],
                const SizedBox(height: 14),
                SoftButton(
                  label: 'В историю',
                  icon: Icons.bookmark_border_rounded,
                  color: Palette.sage,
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
                child: Text(!bothReady ? 'Нужны истории обоих партнёров' : 'Согласуйте время разговора', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.ochre)),
              ),
            PrimaryButton(
              label: switch (topic.stage) {
                TopicStage.base => canStart ? 'К рефлексии' : (!bothReady ? 'Нужны истории' : 'Ждём время'),
                TopicStage.reflection => 'Рефлексия',
                TopicStage.analysis => 'ИИ-анализ',
                TopicStage.talk => 'Живой разговор',
                TopicStage.done => 'В историю',
              },
              icon: switch (topic.stage) {
                TopicStage.base => Icons.arrow_forward_rounded,
                TopicStage.reflection => Icons.psychology_alt_outlined,
                TopicStage.analysis => Icons.auto_awesome_rounded,
                TopicStage.talk => Icons.record_voice_over_outlined,
                TopicStage.done => Icons.bookmark_border_rounded,
              },
              accent: topic.stage == TopicStage.analysis,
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
  const _BaseRow({required this.partner, required this.profile, required this.isMe, required this.onTap});
  final Partner partner;
  final Profile profile;
  final bool isMe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tags = [...profile.values.take(1), ...profile.needs.take(1)];
    return Pressable(
      onTap: onTap,
      scale: .985,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: Palette.surfaceAlt, border: Border.all(color: Palette.border)),
        child: Row(children: [
          Avatar(name: profile.name, partner: partner, size: 38, ring: isMe),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(profile.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium)),
                const SizedBox(width: 6),
                Icon(profile.ready ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 15, color: profile.ready ? Palette.sage : Palette.ochre),
              ]),
              Text(profile.ready ? (tags.isEmpty ? 'История готова' : tags.join(' · ')) : 'Ожидает заполнения', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
          const Icon(Icons.chevron_right_rounded, size: 19, color: Palette.faint),
        ]),
      ),
    );
  }
}
