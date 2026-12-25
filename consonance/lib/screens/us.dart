import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../art.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'profile.dart';

class UsScreen extends StatelessWidget {
  const UsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final ok = await showConfirm(context, title: 'Выйти из аккаунта?', text: 'Локальные данные этого устройства будут очищены.', confirm: 'Выйти', danger: true);
    if (!ok || !context.mounted) return;
    await AppScope.read(context).reset();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final d = store.d;
    final me = store.active;
    final other = me.other;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionHeader(title: '${d.a.name} и ${d.b.name}'),
          const SizedBox(height: 14),
          SurfaceCard(
            radius: 28,
            padding: const EdgeInsets.all(18),
            tint: Palette.accent,
            child: Column(children: [
              Row(children: [
                CoupleAvatars(a: d.a.name, b: d.b.name, size: 50),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(fmtTogether(d.since), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text('${d.topics.length} ${plural(d.topics.length, 'тема', 'темы', 'тем')} · ${d.agreements.length} ${plural(d.agreements.length, 'итог', 'итога', 'итогов')}', style: Theme.of(context).textTheme.bodySmall),
                ])),
                HarmonyVisual(value: store.harmony, size: 76),
              ]),
            ]),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Истории'),
          const SizedBox(height: 10),
          _ProfileCard(partner: me, profile: store.me, isMe: true, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(partner: me)))),
          const SizedBox(height: 10),
          _ProfileCard(partner: other, profile: store.partner, isMe: false, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(partner: other)))),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Устройства'),
          const SizedBox(height: 10),
          SurfaceCard(
            radius: 24,
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Код пары', style: Theme.of(context).textTheme.bodySmall),
                    Text(d.coupleCode, style: const TextStyle(fontFamily: 'Manrope', fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 1.8, color: Palette.ink)),
                  ]),
                ),
                Pill('Копировать', icon: Icons.copy_rounded, selected: true, small: true, onTap: () {
                  Clipboard.setData(ClipboardData(text: d.coupleCode));
                  showToast(context, 'Код пары скопирован');
                }),
              ]),
              const SizedBox(height: 12),
              SoftButton(label: 'Синхронизация с партнёром', icon: Icons.sync_rounded, onTap: () => showSyncSheet(context)),
            ]),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            radius: 24,
            elevated: false,
            color: Palette.surfaceAlt,
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.shield_outlined, size: 18, color: Palette.sage),
                const SizedBox(width: 8),
                Expanded(child: Text('Личный аккаунт · ${store.me.name}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.5))),
                if (d.demo) const Pill('демо', small: true, color: Palette.plum),
              ]),
              const SizedBox(height: 12),
              SoftButton(label: 'Выйти из аккаунта', icon: Icons.logout_rounded, color: Palette.danger, onTap: () => _signOut(context)),
            ]),
          ),
          const SizedBox(height: 18),
          Center(child: Text('Созвучие · v1.1', style: Theme.of(context).textTheme.bodySmall)),
        ]),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.partner, required this.profile, required this.isMe, required this.onTap});
  final Partner partner;
  final Profile profile;
  final bool isMe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tags = profile.values.take(2).toList();
    return SurfaceCard(
      radius: 24,
      padding: const EdgeInsets.all(14),
      tint: isMe ? Palette.accent : Palette.plum,
      onTap: onTap,
      child: Row(children: [
        Avatar(name: profile.name, partner: partner, size: 46, ring: isMe),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Flexible(child: Text(profile.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium)),
            if (isMe) ...[const SizedBox(width: 6), const Pill('вы', selected: true, small: true)],
          ]),
          const SizedBox(height: 2),
          Text(profile.ready ? (tags.isEmpty ? 'История готова' : tags.join(' · ')) : (isMe ? 'Заполните с ИИ' : 'Ждём историю партнёра'), maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
        ])),
        const Icon(Icons.chevron_right_rounded, size: 19, color: Palette.faint),
      ]),
    );
  }
}
