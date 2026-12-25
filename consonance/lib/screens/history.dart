import 'package:flutter/material.dart';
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
    final next = active.isEmpty ? null : ([...active]..sort((a, b) => a.reviewAt.compareTo(b.reviewAt))).first;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 132),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionHeader(eyebrow: 'История', title: 'Договорённости'),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _Stat(value: '${all.length}', label: 'всего', color: Palette.coral)),
            const SizedBox(width: 10),
            Expanded(child: _Stat(value: '${active.length}', label: 'в работе', color: Palette.lilac)),
            const SizedBox(width: 10),
            Expanded(child: _Stat(value: '${done.length}', label: 'готово', color: Palette.mint)),
          ]),
          if (all.isNotEmpty) ...[
            const SizedBox(height: 12),
            AiPanel(
              title: 'ИИ учитывает',
              child: Text('${all.length} ${plural(all.length, 'договорённость', 'договорённости', 'договорённостей')}${next == null ? '' : ' · сверка ${fmtDate(next.reviewAt)}'}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.ink)),
            ),
          ],
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              Pill('Все', selected: _filter == 0, onTap: () => setState(() => _filter = 0)),
              const SizedBox(width: 8),
              Pill('Активные', selected: _filter == 1, color: Palette.lilac, onTap: () => setState(() => _filter = 1)),
              const SizedBox(width: 8),
              Pill('Готово', selected: _filter == 2, color: Palette.mint, onTap: () => setState(() => _filter = 2)),
            ]),
          ),
          const SizedBox(height: 16),
          if (list.isEmpty)
            Glass(
              radius: 32,
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                Container(width: 64, height: 64, decoration: BoxDecoration(shape: BoxShape.circle, color: Palette.mint.withValues(alpha: .12), border: Border.all(color: Palette.mint.withValues(alpha: .25))), child: const Icon(Icons.favorite_rounded, size: 28, color: Palette.mint)),
                const SizedBox(height: 16),
                Text(_filter == 0 ? 'Пока пусто' : 'Здесь пусто', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text('Сохраните первое общее решение.', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                GradientButton(label: 'Новая тема', icon: Icons.add_rounded, onTap: () => showNewTopicSheet(context)),
              ]),
            )
          else
            for (final a in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _AgreementCard(agreement: a, onTap: () => showGlassSheet<void>(context, (ctx) => _AgreementSheet(agreementId: a.id))),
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
  Widget build(BuildContext context) => Glass(
        radius: 24,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(children: [
          Text(value, style: TextStyle(fontFamily: 'Manrope', fontSize: 26, fontWeight: FontWeight.w800, color: color, height: 1)),
          const SizedBox(height: 4),
          Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9, letterSpacing: 1.1)),
        ]),
      );
}

class _AgreementCard extends StatelessWidget {
  const _AgreementCard({required this.agreement, required this.onTap});
  final Agreement agreement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = agreement.status == AgreementStatus.done;
    final c = categoryColor(agreement.category);
    return Glass(
      radius: 28,
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c.withValues(alpha: .12), Colors.white.withValues(alpha: .55)]),
      border: Border.all(color: c.withValues(alpha: .20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Pill(agreement.category, selected: true, color: c, small: true),
          const SizedBox(width: 8),
          Pill(done ? 'Завершена' : 'В работе', icon: done ? Icons.check_rounded : Icons.autorenew_rounded, color: done ? Palette.mint : Palette.lilac, small: true),
          const Spacer(),
          Text(fmtDate(agreement.createdAt), style: Theme.of(context).textTheme.bodySmall),
        ]),
        const SizedBox(height: 12),
        Text(agreement.decision, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 25)),
        const SizedBox(height: 5),
        Text(agreement.topicTitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Palette.muted)),
        const SizedBox(height: 13),
        Row(children: [
          Icon(Icons.event_available_rounded, size: 15, color: done ? Palette.mint : Palette.gold),
          const SizedBox(width: 6),
          Expanded(child: Text(done ? 'Итог подведён' : 'Сверка ${fmtRelative(agreement.reviewAt)}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: done ? Palette.mint : Palette.gold, fontWeight: FontWeight.w700))),
          const CoupleAvatars(a: 'A', b: 'B', size: 22),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded, size: 19, color: Palette.muted),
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
        Row(children: [Pill(a.category, selected: true, color: c, small: true), const SizedBox(width: 8), Pill(done ? 'Завершена' : 'В работе', color: done ? Palette.mint : Palette.lilac, small: true), const Spacer(), Text(fmtDate(a.createdAt), style: Theme.of(context).textTheme.bodySmall)]),
        const SizedBox(height: 14),
        Text(a.decision, style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 31)),
        const SizedBox(height: 6),
        Text(a.topicTitle, style: Theme.of(context).textTheme.bodySmall),
        if (a.details.trim().isNotEmpty) ...[
          const SizedBox(height: 14),
          Glass(radius: 22, blur: 14, shadow: false, padding: const EdgeInsets.all(15), child: Text(a.details, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Palette.ink, height: 1.55))),
        ],
        const SizedBox(height: 14),
        Row(children: [
          const Icon(Icons.event_available_rounded, size: 17, color: Palette.gold),
          const SizedBox(width: 8),
          Expanded(child: Text('Сверка ${fmtDate(a.reviewAt)}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Palette.ink))),
          CoupleAvatars(a: store.d.a.name, b: store.d.b.name, size: 26),
        ]),
        const SizedBox(height: 18),
        if (done) ...[
          Text('ИТОГ', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Palette.mint)),
          const SizedBox(height: 8),
          Glass(
            radius: 24,
            blur: 14,
            shadow: false,
            padding: const EdgeInsets.all(15),
            gradient: LinearGradient(colors: [Palette.mint.withValues(alpha: .14), Colors.white.withValues(alpha: .5)]),
            border: Border.all(color: Palette.mint.withValues(alpha: .24)),
            child: Text(a.outcome.trim().isEmpty ? 'Итог пока не записан.' : '«${a.outcome.trim()}»', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Palette.ink, height: 1.55, fontStyle: FontStyle.italic)),
          ),
        ] else ...[
          Text('ИТОГ', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in const ['Сработало', 'Сработало частично', 'Нужно пересмотреть'])
              Pill(s, selected: _outcome.text == s, color: Palette.mint, small: true, onTap: () => setState(() => _outcome.text = s)),
          ]),
          const SizedBox(height: 10),
          GlassField(controller: _outcome, hint: 'Что сработало?', label: 'Заметка', maxLines: 3, minLines: 2, keyboardType: TextInputType.multiline, onChanged: (_) => setState(() {})),
          const SizedBox(height: 14),
          GradientButton(
            label: 'Завершить',
            icon: Icons.check_rounded,
            onTap: _outcome.text.trim().isEmpty
                ? null
                : () {
                    store.completeAgreement(a!.id, _outcome.text.trim());
                    Navigator.pop(context);
                    showToast(context, 'Итог сохранён в истории');
                  },
          ),
        ],
      ]),
    );
  }
}
