import 'package:flutter/material.dart';
import '../art.dart';
import '../models.dart';
import '../store.dart';
import '../ui.dart';
import 'topics.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final all = store.sortedAgreements;
    final active = all.where((a) => a.status == AgreementStatus.active).toList();
    final done = all.where((a) => a.status == AgreementStatus.done).toList();
    final list = _filter == 1 ? active : (_filter == 2 ? done : all);
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeader(title: 'История'),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _Stat(value: '${all.length}', label: 'всего', color: Palette.ink)),
            const SizedBox(width: 10),
            Expanded(child: _Stat(value: '${active.length}', label: 'в работе', color: Palette.accent)),
            const SizedBox(width: 10),
            Expanded(child: _Stat(value: '${done.length}', label: 'готово', color: Palette.sage)),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Pill('Все', selected: _filter == 0, onTap: () => setState(() => _filter = 0)),
            const SizedBox(width: 8),
            Pill('Активные', selected: _filter == 1, color: Palette.accent, onTap: () => setState(() => _filter = 1)),
            const SizedBox(width: 8),
            Pill('Готово', selected: _filter == 2, color: Palette.sage, onTap: () => setState(() => _filter = 2)),
          ]),
          const SizedBox(height: 16),
          if (list.isEmpty)
            SurfaceCard(
              radius: 28,
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                const CoupleSceneArt(size: 130, variant: 2),
                const SizedBox(height: 14),
                Text('Пока пусто', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: 14),
                PrimaryButton(label: 'Новая тема', icon: Icons.add_rounded, accent: true, onTap: () => showNewTopicSheet(context)),
              ]),
            )
          else
            for (final a in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _AgreementCard(agreement: a, a: store.d.a.name, b: store.d.b.name, onTap: () => showWarmSheet<void>(context, (ctx) => _AgreementSheet(agreementId: a.id))),
              ),
        ]),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});
  final String value;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => SurfaceCard(
        radius: 20,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        child: Column(children: [
          Text(value, style: TextStyle(fontFamily: 'Cormorant', fontSize: 30, fontWeight: FontWeight.w700, color: color, height: 1)),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ]),
      );
}

class _AgreementCard extends StatelessWidget {
  const _AgreementCard({required this.agreement, required this.a, required this.b, required this.onTap});
  final Agreement agreement;
  final String a;
  final String b;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = agreement.status == AgreementStatus.done;
    final c = categoryColor(agreement.category);
    return SurfaceCard(
      radius: 24,
      padding: const EdgeInsets.all(18),
      tint: c,
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Pill(agreement.category, selected: true, color: c, small: true),
          const SizedBox(width: 6),
          Pill(done ? 'Готово' : 'В работе', color: done ? Palette.sage : Palette.accent, small: true),
          const Spacer(),
          Text(fmtDate(agreement.createdAt), style: Theme.of(context).textTheme.bodySmall),
        ]),
        const SizedBox(height: 11),
        Text(agreement.decision, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 23)),
        const SizedBox(height: 4),
        Text(agreement.topicTitle, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        Row(children: [
          Icon(Icons.event_available_rounded, size: 15, color: done ? Palette.sage : Palette.ochre),
          const SizedBox(width: 6),
          Expanded(child: Text(done ? 'Итог подведён' : 'Сверка ${fmtRelative(agreement.reviewAt)}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: done ? Palette.sage : Palette.ochre, fontWeight: FontWeight.w700))),
          CoupleAvatars(a: a, b: b, size: 22),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded, size: 18, color: Palette.faint),
        ]),
      ]),
    );
  }
}

class _AgreementSheet extends StatefulWidget {
  const _AgreementSheet({required this.agreementId});
  final String agreementId;
  @override
  State<_AgreementSheet> createState() => _AgreementSheetState();
}

class _AgreementSheetState extends State<_AgreementSheet> {
  final _outcome = TextEditingController();

  @override
  void dispose() {
    _outcome.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    Agreement? a;
    for (final x in store.d.agreements) {
      if (x.id == widget.agreementId) a = x;
    }
    if (a == null) return const SizedBox.shrink();
    final done = a.status == AgreementStatus.done;
    final c = categoryColor(a.category);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Pill(a.category, selected: true, color: c, small: true), const SizedBox(width: 6), Pill(done ? 'Готово' : 'В работе', color: done ? Palette.sage : Palette.accent, small: true), const Spacer(), Text(fmtDate(a.createdAt), style: Theme.of(context).textTheme.bodySmall)]),
        const SizedBox(height: 12),
        Text(a.decision, style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 28)),
        const SizedBox(height: 4),
        Text(a.topicTitle, style: Theme.of(context).textTheme.bodySmall),
        if (a.details.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          SurfaceCard(radius: 18, elevated: false, color: Palette.surfaceAlt, padding: const EdgeInsets.all(14), child: Text(a.details, style: Theme.of(context).textTheme.bodyLarge)),
        ],
        const SizedBox(height: 14),
        Row(children: [
          const Icon(Icons.event_available_rounded, size: 16, color: Palette.ochre),
          const SizedBox(width: 8),
          Expanded(child: Text('Сверка ${fmtDate(a.reviewAt)}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Palette.ink))),
          CoupleAvatars(a: store.d.a.name, b: store.d.b.name, size: 26),
        ]),
        const SizedBox(height: 16),
        if (done)
          SurfaceCard(
            radius: 20,
            elevated: false,
            tint: Palette.sage,
            padding: const EdgeInsets.all(14),
            child: Text(a.outcome.trim().isEmpty ? 'Итог не записан' : '«${a.outcome.trim()}»', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic)),
          )
        else ...[
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in const ['Сработало', 'Частично', 'Пересмотреть'])
              Pill(s, selected: _outcome.text == s, color: Palette.sage, small: true, onTap: () => setState(() => _outcome.text = s)),
          ]),
          const SizedBox(height: 10),
          WarmField(controller: _outcome, hint: 'Что сработало?', label: 'Итог', maxLines: 3, minLines: 2, keyboardType: TextInputType.multiline, onChanged: (_) => setState(() {})),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Завершить',
            icon: Icons.check_rounded,
            accent: true,
            onTap: _outcome.text.trim().isEmpty
                ? null
                : () {
                    store.completeAgreement(a!.id, _outcome.text.trim());
                    Navigator.pop(context);
                    showToast(context, 'Итог сохранён');
                  },
          ),
        ],
      ]),
    );
  }
}
