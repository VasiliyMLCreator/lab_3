import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'profile.dart';

class UsScreen extends StatelessWidget {
  const UsScreen({super.key});

  Future<void> _reset(BuildContext context) async {
    final ok = await showConfirm(context, title: 'Начать заново?', text: 'Все истории, темы, рефлексии и договорённости будут удалены с этого устройства. Это действие нельзя отменить.', confirm: 'Сбросить', danger: true);
    if (!ok || !context.mounted) return;
    await AppScope.read(context).reset();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final d = store.d;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 132),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionHeader(eyebrow: 'Пара', title: '${d.a.name} и ${d.b.name}'),
          const SizedBox(height: 18),
          Glass(
            radius: 32,
            padding: const EdgeInsets.all(20),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Palette.coral.withValues(alpha: .17), Colors.white.withValues(alpha: .55), Palette.lilac.withValues(alpha: .14)]),
            border: Border.all(color: Palette.peach.withValues(alpha: .22)),
            child: Column(children: [
              Row(children: [
                CoupleAvatars(a: d.a.name, b: d.b.name, size: 56),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${d.a.name} + ${d.b.name}', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26)),
                  const SizedBox(height: 4),
                  Text(fmtTogether(d.since), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.muted)),
                ])),
                const SizedBox(width: 8),
                HarmonyRing(value: store.harmony, size: 86, stroke: 6),
              ]),
              const SizedBox(height: 14),
              Wrap(spacing: 7, runSpacing: 7, children: [
                Pill('${d.topics.length} ${plural(d.topics.length, 'тема', 'темы', 'тем')}', small: true, color: Palette.lilac),
                Pill('${d.agreements.length} ${plural(d.agreements.length, 'договорённость', 'договорённости', 'договорённостей')}', small: true, color: Palette.mint),
              ]),
            ]),
          ),
          const SizedBox(height: 24),
          const SectionHeader(eyebrow: 'Истории', title: 'О себе'),
          const SizedBox(height: 12),
          _ProfileCard(partner: Partner.a, profile: d.a, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen(partner: Partner.a)))),
          const SizedBox(height: 10),
          _ProfileCard(partner: Partner.b, profile: d.b, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen(partner: Partner.b)))),
          const SizedBox(height: 24),
          const SectionHeader(eyebrow: 'Настройки', title: 'Профиль'),
          const SizedBox(height: 12),
          Glass(
            radius: 28,
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              for (final p in Partner.values) ...[
                _RoleRow(partner: p, profile: d.profile(p), active: store.active == p, onTap: () => store.setActive(p)),
                if (p == Partner.a) const SizedBox(height: 8),
              ],
            ]),
          ),
          const SizedBox(height: 14),
          Glass(
            radius: 26,
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.shield_outlined, size: 18, color: Palette.mint),
                const SizedBox(width: 8),
                Expanded(child: Text('Данные — только на устройстве', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.5))),
                if (d.demo) const Pill('демо', small: true, color: Palette.lilac),
              ]),
              const SizedBox(height: 12),
              GlassButton(label: 'Начать заново', icon: Icons.restart_alt_rounded, accent: Palette.danger, onTap: () => _reset(context)),
            ]),
          ),
          const SizedBox(height: 18),
          Center(child: Text('CONSONANCE · бережные разговоры для двоих', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9.5, letterSpacing: 1.8))),
        ]),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.partner, required this.profile, required this.onTap});
  final Partner partner;
  final Profile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tags = [...profile.values.take(2)];
    return Glass(
      radius: 26,
      padding: const EdgeInsets.all(15),
      onTap: onTap,
      gradient: LinearGradient(colors: [(partner == Partner.a ? Palette.coral : Palette.lilac).withValues(alpha: .12), Colors.white.withValues(alpha: .5)]),
      border: Border.all(color: (partner == Partner.a ? Palette.coral : Palette.lilac).withValues(alpha: .20)),
      child: Row(children: [
        Avatar(name: profile.name, partner: partner, size: 48, ring: true),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Flexible(child: Text(profile.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium)),
            const SizedBox(width: 6),
            Icon(profile.ready ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 15, color: profile.ready ? Palette.mint : Palette.gold),
          ]),
          const SizedBox(height: 3),
          Text(profile.ready ? (tags.isEmpty ? 'История заполнена' : tags.join(' · ')) : 'История ждёт знакомства с ИИ', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
        ])),
        const SizedBox(width: 8),
        Pill(profile.ready ? 'Открыть' : 'Заполнить', color: Palette.peach, small: true),
      ]),
    );
  }
}

class _RoleRow extends StatelessWidget {
  const _RoleRow({required this.partner, required this.profile, required this.active, required this.onTap});
  final Partner partner;
  final Profile profile;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        scale: .98,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: active ? Palette.coral.withValues(alpha: .15) : Colors.white.withValues(alpha: .5), border: Border.all(color: active ? Palette.peach.withValues(alpha: .45) : Palette.ink.withValues(alpha: .07))),
          child: Row(children: [
            Avatar(name: profile.name, partner: partner, size: 36, ring: active),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(profile.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.5)),
              Text(partner == Partner.a ? 'Партнёр A' : 'Партнёр B', style: Theme.of(context).textTheme.bodySmall),
            ])),
            if (active) const Pill('сейчас', selected: true, color: Palette.peach, small: true) else const Icon(Icons.swap_horiz_rounded, size: 18, color: Palette.muted),
          ]),
        ),
      );
}
