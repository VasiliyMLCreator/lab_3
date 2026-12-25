import 'package:flutter/material.dart';
import '../store.dart';
import '../ui.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  int _step = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final a = _a.text.trim(), b = _b.text.trim();
    if (a.isEmpty || b.isEmpty) {
      setState(() => _error = 'Введите оба имени');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    await AppScope.read(context).createCouple(a, b);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.read(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AuroraBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: SizedBox(
                height: c.maxHeight - 40,
                child: Column(children: [
                  Row(children: [
                    const AppLogo(size: 34),
                    const SizedBox(width: 10),
                    const Text('CONSONANCE', style: TextStyle(fontFamily: 'Manrope', fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 3, color: Palette.ink)),
                    const Spacer(),
                    Pressable(
                      onTap: _step == 0 ? () => store.loadDemo() : () => setState(() => _step = 0),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        child: Text(_step == 0 ? 'Демо' : 'Назад', style: const TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w700, color: Palette.ink)),
                      ),
                    ),
                  ]),
                  Expanded(
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 420),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: SlideTransition(position: Tween(begin: const Offset(.06, 0), end: Offset.zero).animate(anim), child: child)),
                        child: _step == 0 ? _intro(context, store) : _names(context, store),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _intro(BuildContext context, AppStore store) => Column(
        key: const ValueKey(0),
        mainAxisSize: MainAxisSize.min,
        children: [
          const _HeartArt(size: 220),
          const SizedBox(height: 22),
          Text('Ближе друг к другу', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 34, letterSpacing: -1.2)),
          const SizedBox(height: 8),
          Text('Пространство для двоих', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Palette.muted)),
          const SizedBox(height: 26),
          const _Dots(active: 0),
          const SizedBox(height: 26),
          Pressable(
            onTap: () => setState(() => _step = 1),
            scale: .94,
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Palette.ink, boxShadow: [BoxShadow(color: Palette.ink.withValues(alpha: .22), blurRadius: 20, offset: const Offset(0, 10))]),
              child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 24),
            ),
          ),
          const SizedBox(height: 14),
          Pressable(
            onTap: () => store.loadDemo(),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text('Посмотреть демо', style: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w600, color: Palette.muted)),
            ),
          ),
        ],
      );

  Widget _names(BuildContext context, AppStore store) => Column(
        key: const ValueKey(1),
        mainAxisSize: MainAxisSize.min,
        children: [
          const _HeartArt(size: 132),
          const SizedBox(height: 16),
          Text('Как вас зовут?', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 30, letterSpacing: -1)),
          const SizedBox(height: 6),
          Text('Два имени — и можно начинать', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 22),
          Glass(
            radius: 32,
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              GlassField(controller: _a, hint: 'Например, Аня', label: 'Вы', textCapitalization: TextCapitalization.words, textInputAction: TextInputAction.next),
              const SizedBox(height: 10),
              GlassField(controller: _b, hint: 'Например, Максим', label: 'Партнёр', textCapitalization: TextCapitalization.words, textInputAction: TextInputAction.done, onSubmitted: (_) => _create()),
              if (_error != null) Padding(padding: const EdgeInsets.only(top: 8, left: 4), child: Align(alignment: Alignment.centerLeft, child: Text(_error!, style: const TextStyle(fontFamily: 'Manrope', fontSize: 12, fontWeight: FontWeight.w600, color: Palette.danger)))),
              const SizedBox(height: 14),
              GradientButton(label: 'Начать', icon: Icons.arrow_forward_rounded, busy: _busy, onTap: _create),
            ]),
          ),
          const SizedBox(height: 8),
          Pressable(
            onTap: () => store.loadDemo(),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text('Посмотреть демо', style: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w600, color: Palette.muted)),
            ),
          ),
        ],
      );
}

class _Dots extends StatelessWidget {
  const _Dots({required this.active});
  final int active;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < 3; i++) ...[
          AnimatedContainer(duration: const Duration(milliseconds: 260), width: i == active ? 22 : 7, height: 7, decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: i == active ? Palette.ink : Palette.ink.withValues(alpha: .14))),
          if (i < 2) const SizedBox(width: 7),
        ],
      ]);
}

class _HeartArt extends StatelessWidget {
  const _HeartArt({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size * .86, child: CustomPaint(painter: _HeartPainter()));
}

class _HeartPainter extends CustomPainter {
  Path _heart(Offset c, double s) {
    final p = Path();
    p.moveTo(c.dx, c.dy + s * .9);
    p.cubicTo(c.dx - s * 1.45, c.dy + s * .1, c.dx - s * .9, c.dy - s * .95, c.dx, c.dy - s * .25);
    p.cubicTo(c.dx + s * .9, c.dy - s * .95, c.dx + s * 1.45, c.dy + s * .1, c.dx, c.dy + s * .9);
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final bg = Paint()..color = Colors.white.withValues(alpha: .55);
    canvas.drawCircle(Offset(w * .5, h * .52), w * .38, bg);
    final big = _heart(Offset(w * .48, h * .53), w * .27);
    canvas.drawPath(big.shift(const Offset(0, 10)), Paint()..color = Palette.coral.withValues(alpha: .22)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16));
    canvas.drawPath(big, Paint()..shader = const LinearGradient(colors: [Color(0xFFF8C6A8), Color(0xFFF28B72)], begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(Rect.fromCircle(center: Offset(w * .48, h * .53), radius: w * .34)));
    final small = _heart(Offset(w * .76, h * .3), w * .115);
    canvas.drawPath(small, Paint()..shader = const LinearGradient(colors: [Color(0xFF9ADFD4), Color(0xFF4FB8A8)], begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(Rect.fromCircle(center: Offset(w * .76, h * .3), radius: w * .16)));
    canvas.drawCircle(Offset(w * .2, h * .28), w * .018, Paint()..color = Palette.coral.withValues(alpha: .55));
    canvas.drawCircle(Offset(w * .84, h * .72), w * .014, Paint()..color = Palette.lilac.withValues(alpha: .45));
    canvas.drawCircle(Offset(w * .26, h * .78), w * .011, Paint()..color = Palette.gold.withValues(alpha: .65));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
