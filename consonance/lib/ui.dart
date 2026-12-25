import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models.dart';
import 'store.dart';

class Palette {
  static const bg = Color(0xFFF7F0E7);
  static const bg2 = Color(0xFFF1E9DD);
  static const cream = Color(0xFFFFFBF5);
  static const ink = Color(0xFF1E2438);
  static const muted = Color(0xFF6F6A78);
  static const faint = Color(0xFFA69F9A);
  static const coral = Color(0xFFF28B72);
  static const peach = Color(0xFFF6C3A5);
  static const rose = Color(0xFFE98FA8);
  static const lilac = Color(0xFF7C7AD6);
  static const mint = Color(0xFF4FB8A8);
  static const gold = Color(0xFFE8B36A);
  static const danger = Color(0xFFD95C5C);
  static const dark = Color(0xFF1E2438);
}

Color categoryColor(String c) => switch (c) {
      'Быт' => Palette.peach,
      'Близость' => Palette.rose,
      'Планы' => Palette.lilac,
      'Деньги' => Palette.mint,
      'Границы' => Palette.gold,
      'Коммуникация' => Palette.coral,
      _ => Palette.lilac,
    };

const serif = TextStyle(fontFamily: 'Cormorant', fontWeight: FontWeight.w600, color: Palette.ink, height: 1.02, letterSpacing: -0.4);
const serifItalic = TextStyle(fontFamily: 'Cormorant', fontStyle: FontStyle.italic, fontWeight: FontWeight.w500, color: Palette.ink, height: 1.05);

class _GlassTransitions extends PageTransitionsBuilder {
  const _GlassTransitions();
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    return FadeTransition(opacity: curved, child: SlideTransition(position: Tween(begin: const Offset(0.05, 0.025), end: Offset.zero).animate(curved), child: child));
  }
}

ThemeData appTheme() {
  final base = ThemeData.light(useMaterial3: true);
  final text = base.textTheme.apply(fontFamily: 'Manrope', bodyColor: Palette.ink, displayColor: Palette.ink);
  return base.copyWith(
    scaffoldBackgroundColor: Palette.bg,
    colorScheme: const ColorScheme.light(primary: Palette.coral, secondary: Palette.lilac, surface: Palette.cream, onSurface: Palette.ink),
    textTheme: text.copyWith(
      displayLarge: const TextStyle(fontFamily: 'Cormorant', fontSize: 56, height: 0.94, fontWeight: FontWeight.w600, color: Palette.ink, letterSpacing: -1.2),
      displayMedium: const TextStyle(fontFamily: 'Cormorant', fontSize: 42, height: 1.0, fontWeight: FontWeight.w600, color: Palette.ink, letterSpacing: -0.8),
      headlineLarge: const TextStyle(fontFamily: 'Manrope', fontSize: 28, height: 1.1, fontWeight: FontWeight.w800, color: Palette.ink, letterSpacing: -0.8),
      headlineMedium: const TextStyle(fontFamily: 'Manrope', fontSize: 22, height: 1.16, fontWeight: FontWeight.w800, color: Palette.ink, letterSpacing: -0.5),
      titleLarge: const TextStyle(fontFamily: 'Manrope', fontSize: 17, height: 1.25, fontWeight: FontWeight.w800, color: Palette.ink, letterSpacing: -0.3),
      titleMedium: const TextStyle(fontFamily: 'Manrope', fontSize: 14.5, height: 1.3, fontWeight: FontWeight.w700, color: Palette.ink, letterSpacing: -0.1),
      bodyLarge: const TextStyle(fontFamily: 'Manrope', fontSize: 14.5, height: 1.55, fontWeight: FontWeight.w500, color: Palette.ink),
      bodyMedium: const TextStyle(fontFamily: 'Manrope', fontSize: 13.5, height: 1.5, fontWeight: FontWeight.w500, color: Palette.muted),
      bodySmall: const TextStyle(fontFamily: 'Manrope', fontSize: 12, height: 1.4, fontWeight: FontWeight.w500, color: Palette.muted),
      labelLarge: const TextStyle(fontFamily: 'Manrope', fontSize: 14, height: 1.2, fontWeight: FontWeight.w700, color: Palette.ink, letterSpacing: 0.1),
      labelSmall: const TextStyle(fontFamily: 'Manrope', fontSize: 10.5, height: 1.2, fontWeight: FontWeight.w800, color: Palette.faint, letterSpacing: 1.4),
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    splashColor: Colors.transparent,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.android: _GlassTransitions(),
      TargetPlatform.windows: _GlassTransitions(),
      TargetPlatform.linux: _GlassTransitions(),
      TargetPlatform.fuchsia: _GlassTransitions(),
    }),
  );
}

class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, required this.child});
  final Widget child;
  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 24))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF9F3EB), Color(0xFFF4EDE3), Color(0xFFF7F0E7)]))),
        RepaintBoundary(child: AnimatedBuilder(animation: _c, builder: (_, _) => CustomPaint(painter: _AuroraPainter(_c.value)))),
        widget.child,
      ]);
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, a = t * 2 * math.pi;
    final blobs = [
      (Offset(w * (0.12 + 0.08 * math.sin(a)), h * (0.12 + 0.05 * math.cos(a))), w * 0.78, Palette.coral.withValues(alpha: .18)),
      (Offset(w * (0.92 + 0.06 * math.cos(a + 1)), h * (0.30 + 0.08 * math.sin(a + 1))), w * 0.82, Palette.lilac.withValues(alpha: .10)),
      (Offset(w * (0.34 + 0.10 * math.sin(a + 2)), h * (0.78 + 0.06 * math.cos(a + 2))), w * 0.9, Palette.mint.withValues(alpha: .12)),
      (Offset(w * (0.86 + 0.05 * math.sin(a + 3)), h * (0.92 + 0.04 * math.cos(a + 3))), w * 0.72, Palette.peach.withValues(alpha: .22)),
    ];
    for (final b in blobs) {
      final paint = Paint()..shader = RadialGradient(colors: [b.$3, b.$3.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: b.$1, radius: b.$2));
      canvas.drawCircle(b.$1, b.$2, paint);
    }
    final vignette = Paint()..shader = const RadialGradient(radius: 1.15, colors: [Colors.transparent, Color(0x55FFFFFF)]).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, vignette);
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter old) => old.t != t;
}

class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.scale = .97, this.haptic = true});
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
        onTapUp: widget.onTap == null ? null : (_) => setState(() => _down = false),
        onTapCancel: widget.onTap == null ? null : () => setState(() => _down = false),
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) HapticFeedback.lightImpact();
                widget.onTap!();
              },
        child: AnimatedScale(scale: _down ? widget.scale : 1, duration: const Duration(milliseconds: 140), curve: Curves.easeOut, child: widget.child),
      );
}

class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.radius = 28, this.blur = 24, this.onTap, this.border, this.gradient, this.shadow = true, this.width});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double blur;
  final VoidCallback? onTap;
  final BoxBorder? border;
  final Gradient? gradient;
  final bool shadow;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final fill = gradient ?? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white.withValues(alpha: .78), Colors.white.withValues(alpha: .48)]);
    final body = Container(
      width: width,
      decoration: BoxDecoration(borderRadius: r, boxShadow: shadow ? [BoxShadow(color: Palette.ink.withValues(alpha: .08), blurRadius: 28, offset: const Offset(0, 12)), BoxShadow(color: Colors.white.withValues(alpha: .7), blurRadius: 1, offset: const Offset(0, 1))] : null),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: BoxDecoration(borderRadius: r, gradient: fill, border: border ?? Border.all(color: Colors.white.withValues(alpha: .88), width: 1)),
            child: Stack(children: [
              Positioned(top: 0, left: radius * .6, right: radius * .6, child: Container(height: 1, decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.transparent, Colors.white.withValues(alpha: .95), Colors.transparent])))),
              Padding(padding: padding, child: child),
            ]),
          ),
        ),
      ),
    );
    return onTap == null ? body : Pressable(onTap: onTap, child: body);
  }
}

class GradientText extends StatelessWidget {
  const GradientText(this.text, {super.key, required this.style, this.colors = const [Palette.coral, Palette.lilac, Palette.mint], this.textAlign});
  final String text;
  final TextStyle style;
  final List<Color> colors;
  final TextAlign? textAlign;
  @override
  Widget build(BuildContext context) => ShaderMask(
        shaderCallback: (bounds) => LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight).createShader(bounds),
        blendMode: BlendMode.srcIn,
        child: Text(text, textAlign: textAlign, style: style.copyWith(color: Colors.white)),
      );
}

class GradientButton extends StatelessWidget {
  const GradientButton({super.key, required this.label, this.onTap, this.icon, this.busy = false, this.height = 56, this.colors = const [Color(0xFF2B314A), Color(0xFF1C2135)], this.expand = true});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool busy;
  final double height;
  final List<Color> colors;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !busy;
    final button = AnimatedOpacity(
      opacity: enabled ? 1 : .42,
      duration: const Duration(milliseconds: 200),
      child: Container(
        height: height,
        width: expand ? double.infinity : null,
        padding: EdgeInsets.symmetric(horizontal: expand ? 20 : 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
          boxShadow: enabled ? [BoxShadow(color: Palette.ink.withValues(alpha: .22), blurRadius: 24, offset: const Offset(0, 10))] : null,
        ),
        child: Row(mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
          if (busy) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) else if (icon != null) Icon(icon, size: 19, color: Colors.white),
          if (busy || icon != null) const SizedBox(width: 9),
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Manrope', fontSize: 14.5, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -.1))),
        ]),
      ),
    );
    return Pressable(onTap: enabled ? onTap : null, scale: .975, child: button);
  }
}

class GlassButton extends StatelessWidget {
  const GlassButton({super.key, required this.label, this.onTap, this.icon, this.expand = true, this.height = 52, this.accent = Palette.ink});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool expand;
  final double height;
  final Color accent;

  @override
  Widget build(BuildContext context) => Glass(
        radius: height / 2,
        blur: 18,
        shadow: false,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        border: Border.all(color: Palette.ink.withValues(alpha: .08)),
        onTap: onTap,
        child: SizedBox(
          height: height - 2,
          width: expand ? double.infinity : null,
          child: Row(mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, size: 17, color: accent), const SizedBox(width: 7)],
            Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w700, color: accent))),
          ]),
        ),
      );
}

class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.selected = false, this.onTap, this.icon, this.color, this.small = false});
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? color;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Palette.coral;
    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.symmetric(horizontal: small ? 10 : 13, vertical: small ? 6 : 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: selected ? c.withValues(alpha: .18) : Colors.white.withValues(alpha: .58),
        border: Border.all(color: selected ? c.withValues(alpha: .55) : Palette.ink.withValues(alpha: .07)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: small ? 12 : 14, color: selected ? c : Palette.muted), const SizedBox(width: 5)],
        Text(label, style: TextStyle(fontFamily: 'Manrope', fontSize: small ? 11 : 12.5, fontWeight: FontWeight.w600, color: selected ? Palette.ink : Palette.muted)),
      ]),
    );
    return onTap == null ? child : Pressable(onTap: onTap, scale: .95, child: child);
  }
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.partner = Partner.a, this.size = 44, this.ring = false});
  final String name;
  final Partner partner;
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final c1 = partner == Partner.a ? Palette.coral : Palette.lilac;
    final c2 = partner == Partner.a ? Palette.peach : Palette.mint;
    final inner = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [c1, c2], begin: Alignment.topLeft, end: Alignment.bottomRight)),
      child: Text(initials(name), style: TextStyle(fontFamily: 'Manrope', fontSize: size * .32, fontWeight: FontWeight.w800, color: Palette.dark, letterSpacing: -.3)),
    );
    if (!ring) return inner;
    return Container(padding: const EdgeInsets.all(2.5), decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [c1, c2], begin: Alignment.topLeft, end: Alignment.bottomRight)), child: Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(shape: BoxShape.circle, color: Palette.bg), child: inner));
  }
}

class CoupleAvatars extends StatelessWidget {
  const CoupleAvatars({super.key, required this.a, required this.b, this.size = 40});
  final String a;
  final String b;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size * 1.72,
        height: size,
        child: Stack(children: [
          Positioned(left: 0, child: _ringed(Avatar(name: a, partner: Partner.a, size: size))),
          Positioned(left: size * .72, child: _ringed(Avatar(name: b, partner: Partner.b, size: size))),
        ]),
      );

  Widget _ringed(Widget child) => Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(color: Palette.bg, shape: BoxShape.circle), child: child);
}

class GlassField extends StatelessWidget {
  const GlassField({super.key, required this.controller, this.hint, this.label, this.maxLines = 1, this.minLines, this.onChanged, this.keyboardType, this.textInputAction, this.onSubmitted, this.autofocus = false, this.prefixIcon, this.textCapitalization = TextCapitalization.sentences});
  final TextEditingController controller;
  final String? hint;
  final String? label;
  final int maxLines;
  final int? minLines;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final IconData? prefixIcon;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (label != null) Padding(padding: const EdgeInsets.only(left: 4, bottom: 8), child: Text(label!.toUpperCase(), style: Theme.of(context).textTheme.labelSmall)),
        TextField(
          controller: controller,
          maxLines: maxLines,
          minLines: minLines,
          onChanged: onChanged,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
          autofocus: autofocus,
          textCapitalization: textCapitalization,
          style: const TextStyle(fontFamily: 'Manrope', fontSize: 14.5, height: 1.45, fontWeight: FontWeight.w500, color: Palette.ink),
          cursorColor: Palette.peach,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontFamily: 'Manrope', fontSize: 13.5, height: 1.4, color: Palette.faint, fontWeight: FontWeight.w400),
            filled: true,
            fillColor: Colors.white.withValues(alpha: .58),
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 18, color: Palette.muted),
            prefixIconConstraints: const BoxConstraints(minWidth: 46, minHeight: 0),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Palette.ink.withValues(alpha: .07))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Palette.coral.withValues(alpha: .55), width: 1.3)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          ),
        ),
      ]);
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.eyebrow, required this.title, this.subtitle, this.trailing});
  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Text(eyebrow.toUpperCase(), style: Theme.of(context).textTheme.labelSmall)), ?trailing]),
        const SizedBox(height: 8),
        Text(title, style: Theme.of(context).textTheme.headlineLarge),
        if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium)),
      ]);
}

class AiOrb extends StatefulWidget {
  const AiOrb({super.key, this.size = 44});
  final double size;
  @override
  State<AiOrb> createState() => _AiOrbState();
}

class _AiOrbState extends State<AiOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [Palette.peach, Palette.coral, Palette.lilac, Palette.mint], begin: Alignment.topLeft, end: Alignment.bottomRight),
            boxShadow: [BoxShadow(color: Palette.lilac.withValues(alpha: .22 + .18 * _c.value), blurRadius: 16 + 10 * _c.value, spreadRadius: 1)],
          ),
          child: Icon(Icons.auto_awesome_rounded, size: widget.size * .46, color: Palette.dark),
        ),
      );
}

class AiBadge extends StatelessWidget {
  const AiBadge({super.key, this.label = 'ИИ', this.onDark = false});
  final String label;
  final bool onDark;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), gradient: LinearGradient(colors: onDark ? [Colors.white.withValues(alpha: .22), Colors.white.withValues(alpha: .10)] : [Palette.lilac.withValues(alpha: .16), Palette.mint.withValues(alpha: .14)]), border: Border.all(color: onDark ? Colors.white.withValues(alpha: .30) : Palette.lilac.withValues(alpha: .30))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.auto_awesome_rounded, size: 11, color: onDark ? Colors.white : Palette.lilac),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontFamily: 'Manrope', fontSize: 10.5, fontWeight: FontWeight.w800, color: onDark ? Colors.white : Palette.ink, letterSpacing: .3)),
        ]),
      );
}

class AiPanel extends StatelessWidget {
  const AiPanel({super.key, required this.title, required this.child, this.trailing, this.icon = Icons.auto_awesome_rounded});
  final String title;
  final Widget child;
  final Widget? trailing;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Glass(
        radius: 28,
        padding: const EdgeInsets.all(18),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Palette.lilac.withValues(alpha: .08), Colors.white.withValues(alpha: .62), Palette.mint.withValues(alpha: .07)]),
        border: Border.all(color: Palette.lilac.withValues(alpha: .22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const AiOrb(size: 34), const SizedBox(width: 10), Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)), ?trailing]),
          const SizedBox(height: 12),
          child,
        ]),
      );
}

class HarmonyRing extends StatelessWidget {
  const HarmonyRing({super.key, required this.value, this.size = 118, this.label = 'созвучие', this.stroke = 9, this.onDark = false});
  final int value;
  final double size;
  final String label;
  final double stroke;
  final bool onDark;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value / 100),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(v, stroke, onDark),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${(v * 100).round()}%', style: TextStyle(fontFamily: 'Manrope', fontSize: size * .27, fontWeight: FontWeight.w800, color: onDark ? Colors.white : Palette.ink, height: 1, letterSpacing: -1)),
                const SizedBox(height: 3),
                Text(label, style: TextStyle(fontFamily: 'Manrope', fontSize: size * .085, fontWeight: FontWeight.w600, color: onDark ? Colors.white.withValues(alpha: .72) : Palette.muted, letterSpacing: .2)),
              ]),
            ),
          ),
        ),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.stroke, this.onDark);
  final double v, stroke;
  final bool onDark;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - stroke) / 2;
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = onDark ? Colors.white.withValues(alpha: .22) : Palette.ink.withValues(alpha: .08)
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bg);
    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(colors: [Palette.peach, Palette.coral, Palette.lilac, Palette.mint, Palette.peach], transform: GradientRotation(-math.pi / 2)).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -math.pi / 2, 2 * math.pi * v.clamp(0, 1), false, fg);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.v != v || old.stroke != stroke || old.onDark != onDark;
}

class StageRail extends StatelessWidget {
  const StageRail({super.key, required this.stage});
  final TopicStage stage;

  @override
  Widget build(BuildContext context) {
    final current = stage.index;
    return Row(children: [
      for (var i = 0; i < TopicStage.values.length; i++)
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == TopicStage.values.length - 1 ? 0 : 6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  gradient: i <= current ? const LinearGradient(colors: [Palette.coral, Palette.lilac]) : null,
                  color: i <= current ? null : Palette.ink.withValues(alpha: .08),
                ),
              ),
              const SizedBox(height: 7),
              Text(TopicStage.values[i].shortLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Manrope', fontSize: 9.5, fontWeight: i == current ? FontWeight.w800 : FontWeight.w600, color: i == current ? Palette.ink : (i < current ? Palette.coral : Palette.faint), letterSpacing: .1)),
            ]),
          ),
        ),
    ]);
  }
}

class TypingDots extends StatefulWidget {
  const TypingDots({super.key, this.color = Palette.lilac});
  final Color color;
  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: EdgeInsets.only(right: i == 2 ? 0 : 5),
              child: Builder(builder: (_) {
                final p = (math.sin(_c.value * 2 * math.pi - i * .8) + 1) / 2;
                return Transform.translate(offset: Offset(0, -2.5 * p), child: Opacity(opacity: .35 + .65 * p, child: Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color))));
              }),
            ),
        ]),
      );
}

class AiThinking extends StatelessWidget {
  const AiThinking({super.key, this.text = 'ИИ думает…'});
  final String text;
  @override
  Widget build(BuildContext context) => Row(children: [
        const AiOrb(size: 38),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(text, style: const TextStyle(fontFamily: 'Manrope', fontSize: 13.5, fontWeight: FontWeight.w700, color: Palette.ink)),
          const SizedBox(height: 5),
          const TypingDots(),
        ])),
      ]);
}

class GlassPage extends StatelessWidget {
  const GlassPage({super.key, required this.title, required this.child, this.trailing, this.eyebrow, this.bottomPadding = 32});
  final String title;
  final Widget child;
  final Widget? trailing;
  final String? eyebrow;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: true,
        body: AuroraBackground(
          child: SafeArea(
            bottom: false,
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                child: Row(children: [
                  Glass(radius: 21, blur: 16, shadow: false, padding: EdgeInsets.zero, border: Border.all(color: Palette.ink.withValues(alpha: .08)), onTap: () => Navigator.of(context).maybePop(), child: const SizedBox(width: 42, height: 42, child: Icon(Icons.arrow_back_ios_new_rounded, size: 17, color: Palette.ink))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (eyebrow != null) Text(eyebrow!.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
                      if (eyebrow != null) const SizedBox(height: 2),
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleLarge),
                    ]),
                  ),
                  ?trailing,
                ]),
              ),
              Expanded(child: child),
            ]),
          ),
        ),
      );
}

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 42});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .34),
          gradient: const LinearGradient(colors: [Palette.peach, Palette.coral, Palette.lilac], begin: Alignment.topLeft, end: Alignment.bottomRight),
          boxShadow: [BoxShadow(color: Palette.coral.withValues(alpha: .35), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Stack(alignment: Alignment.center, children: [
          Positioned(left: size * .19, child: Container(width: size * .35, height: size * .35, decoration: BoxDecoration(shape: BoxShape.circle, color: Palette.dark.withValues(alpha: .78)))),
          Positioned(right: size * .19, child: Container(width: size * .35, height: size * .35, decoration: BoxDecoration(shape: BoxShape.circle, color: Palette.dark.withValues(alpha: .42)))),
        ]),
      );
}

class RolePill extends StatelessWidget {
  const RolePill({super.key});
  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return Pressable(
      onTap: () => showRoleSheet(context),
      scale: .96,
      child: Glass(
        radius: 999,
        blur: 18,
        shadow: false,
        padding: const EdgeInsets.fromLTRB(6, 6, 10, 6),
        border: Border.all(color: Palette.ink.withValues(alpha: .08)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          CoupleAvatars(a: store.name(Partner.a), b: store.name(Partner.b), size: 27),
          const SizedBox(width: 7),
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 78), child: Text(store.me.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Manrope', fontSize: 12.5, fontWeight: FontWeight.w700, color: Palette.ink))),
          const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Palette.muted),
        ]),
      ),
    );
  }
}

OverlayEntry? _toast;
Timer? _toastTimer;

void showToast(BuildContext context, String text, {IconData icon = Icons.check_circle_rounded}) {
  _toastTimer?.cancel();
  if (_toast != null && _toast!.mounted) _toast!.remove();
  final overlay = Overlay.of(context);
  final entry = OverlayEntry(
    builder: (ctx) => Positioned(
      left: 20,
      right: 20,
      bottom: 104,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 12 * (1 - v)), child: child)),
          child: Glass(
            radius: 22,
            blur: 24,
            shadow: true,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            gradient: const LinearGradient(colors: [Color(0xFAFFFFFF), Color(0xF7F7F2FF)]),
            border: Border.all(color: Palette.ink.withValues(alpha: .08)),
            child: Row(children: [
              Icon(icon, size: 18, color: Palette.mint),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: const TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w600, color: Palette.ink))),
            ]),
          ),
        ),
      ),
    ),
  );
  _toast = entry;
  overlay.insert(entry);
  _toastTimer = Timer(const Duration(milliseconds: 2400), () {
    if (_toast == entry) {
      if (entry.mounted) entry.remove();
      _toast = null;
    }
  });
}

Future<T?> showGlassSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Palette.ink.withValues(alpha: .32),
      elevation: 0,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: Glass(
          radius: 36,
          blur: 32,
          padding: EdgeInsets.zero,
          shadow: false,
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xF7FFFFFF), Color(0xF2F7F2FF)]),
          border: Border.all(color: Colors.white.withValues(alpha: .9)),
          child: SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .92),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Padding(padding: const EdgeInsets.only(top: 10, bottom: 4), child: Container(width: 42, height: 4, decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: Palette.ink.withValues(alpha: .16)))),
                Flexible(child: builder(ctx)),
              ]),
            ),
          ),
        ),
      ),
    );

Future<bool> showConfirm(BuildContext context, {required String title, required String text, String confirm = 'Да', String cancel = 'Отмена', bool danger = false}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Glass(
        radius: 32,
        blur: 30,
        padding: const EdgeInsets.all(24),
        gradient: const LinearGradient(colors: [Color(0xF7FFFFFF), Color(0xF2F7F2FF)]),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(ctx).textTheme.headlineMedium),
          const SizedBox(height: 10),
          Text(text, style: Theme.of(ctx).textTheme.bodyMedium),
          const SizedBox(height: 22),
          Row(children: [
            Expanded(child: GlassButton(label: cancel, onTap: () => Navigator.pop(ctx, false))),
            const SizedBox(width: 10),
            Expanded(child: GradientButton(label: confirm, height: 52, colors: danger ? const [Color(0xFFFF9A9A), Palette.danger] : const [Palette.peach, Palette.coral], onTap: () => Navigator.pop(ctx, true))),
          ]),
        ]),
      ),
    ),
  );
  return result ?? false;
}

Future<void> showRoleSheet(BuildContext context) => showGlassSheet<void>(context, (ctx) {
      final store = AppScope.of(ctx);
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Кто сейчас в приложении?', style: Theme.of(ctx).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text('Одно устройство — два голоса. Переключайтесь, чтобы заполнить истории и рефлексии обоих партнёров.', style: Theme.of(ctx).textTheme.bodyMedium),
          const SizedBox(height: 18),
          for (final p in Partner.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Glass(
                radius: 22,
                blur: 14,
                shadow: false,
                padding: const EdgeInsets.all(14),
                onTap: () {
                  store.setActive(p);
                  Navigator.pop(ctx);
                },
                gradient: store.active == p ? LinearGradient(colors: [Palette.coral.withValues(alpha: .22), Palette.peach.withValues(alpha: .08)]) : null,
                border: Border.all(color: store.active == p ? Palette.coral.withValues(alpha: .5) : Palette.ink.withValues(alpha: .07)),
                child: Row(children: [
                  Avatar(name: store.name(p), partner: p, size: 44, ring: true),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(store.name(p), style: Theme.of(ctx).textTheme.titleMedium),
                    Text(p == Partner.a ? 'Партнёр A' : 'Партнёр B', style: Theme.of(ctx).textTheme.bodySmall),
                  ])),
                  if (store.active == p) const Icon(Icons.check_circle_rounded, color: Palette.peach, size: 22),
                ]),
              ),
            ),
        ]),
      );
    });
