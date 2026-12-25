import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'art.dart';
import 'models.dart';
import 'store.dart';

/// Anthropic Claude-inspired warm parchment & terracotta palette.
class Palette {
  static const bg = Color(0xFFF5F2EB);
  static const surface = Color(0xFFFFFEFC);
  static const surfaceAlt = Color(0xFFEFECE4);
  static const border = Color(0xFFE5DFD4);
  static const ink = Color(0xFF1D1C1A);
  static const muted = Color(0xFF6B6860);
  static const faint = Color(0xFFA09C93);
  static const accent = Color(0xFFD97757);
  static const accentDark = Color(0xFFC16040);
  static const accentSoft = Color(0xFFF7E7DF);
  static const sage = Color(0xFF4F826D);
  static const sageSoft = Color(0xFFE4EFE9);
  static const ochre = Color(0xFFC58D43);
  static const ochreSoft = Color(0xFFF6ECDB);
  static const plum = Color(0xFF7B6D9E);
  static const plumSoft = Color(0xFFECE9F5);
  static const rose = Color(0xFFC96E7E);
  static const roseSoft = Color(0xFFF7E8EB);
  static const danger = Color(0xFFC64B42);
}

Color categoryColor(String c) => switch (c) {
      'Быт' => Palette.accent,
      'Близость' => Palette.rose,
      'Планы' => Palette.plum,
      'Деньги' => Palette.sage,
      'Границы' => Palette.ochre,
      'Коммуникация' => Palette.accentDark,
      _ => Palette.plum,
    };

class _SmoothTransitions extends PageTransitionsBuilder {
  const _SmoothTransitions();
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final c = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    return FadeTransition(opacity: c, child: SlideTransition(position: Tween(begin: const Offset(0.04, 0), end: Offset.zero).animate(c), child: child));
  }
}

ThemeData appTheme() {
  final base = ThemeData.light(useMaterial3: true);
  final text = base.textTheme.apply(fontFamily: 'Manrope', bodyColor: Palette.ink, displayColor: Palette.ink);
  return base.copyWith(
    scaffoldBackgroundColor: Palette.bg,
    colorScheme: const ColorScheme.light(primary: Palette.accent, secondary: Palette.sage, surface: Palette.surface, onSurface: Palette.ink),
    textTheme: text.copyWith(
      displayLarge: const TextStyle(fontFamily: 'Cormorant', fontSize: 46, height: 0.96, fontWeight: FontWeight.w600, color: Palette.ink, letterSpacing: -1.0),
      displayMedium: const TextStyle(fontFamily: 'Cormorant', fontSize: 36, height: 1.0, fontWeight: FontWeight.w600, color: Palette.ink, letterSpacing: -0.6),
      headlineLarge: const TextStyle(fontFamily: 'Cormorant', fontSize: 32, height: 1.04, fontWeight: FontWeight.w600, color: Palette.ink, letterSpacing: -0.5),
      headlineMedium: const TextStyle(fontFamily: 'Cormorant', fontSize: 25, height: 1.1, fontWeight: FontWeight.w600, color: Palette.ink, letterSpacing: -0.3),
      titleLarge: const TextStyle(fontFamily: 'Manrope', fontSize: 17, height: 1.25, fontWeight: FontWeight.w700, color: Palette.ink, letterSpacing: -0.3),
      titleMedium: const TextStyle(fontFamily: 'Manrope', fontSize: 14.5, height: 1.3, fontWeight: FontWeight.w700, color: Palette.ink, letterSpacing: -0.1),
      bodyLarge: const TextStyle(fontFamily: 'Manrope', fontSize: 14.5, height: 1.55, fontWeight: FontWeight.w500, color: Palette.ink),
      bodyMedium: const TextStyle(fontFamily: 'Manrope', fontSize: 13.5, height: 1.48, fontWeight: FontWeight.w500, color: Palette.muted),
      bodySmall: const TextStyle(fontFamily: 'Manrope', fontSize: 12, height: 1.4, fontWeight: FontWeight.w500, color: Palette.muted),
      labelLarge: const TextStyle(fontFamily: 'Manrope', fontSize: 14, height: 1.2, fontWeight: FontWeight.w700, color: Palette.ink),
      labelSmall: const TextStyle(fontFamily: 'Manrope', fontSize: 11, height: 1.2, fontWeight: FontWeight.w700, color: Palette.muted, letterSpacing: 0.2),
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    splashColor: Colors.transparent,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.android: _SmoothTransitions(),
      TargetPlatform.windows: _SmoothTransitions(),
      TargetPlatform.linux: _SmoothTransitions(),
      TargetPlatform.fuchsia: _SmoothTransitions(),
    }),
  );
}

/// Zero-overhead warm linen canvas (no per-frame repaint loop).
class WarmCanvas extends StatelessWidget {
  const WarmCanvas({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8F5EF), Palette.bg, Color(0xFFF1ECE3)],
          ),
        ),
        child: child,
      );
}

class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.scale = .975, this.haptic = true});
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
                if (widget.haptic) HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: AnimatedScale(scale: _down ? widget.scale : 1, duration: const Duration(milliseconds: 120), curve: Curves.easeOut, child: widget.child),
      );
}

/// Volumetric elevated warm-paper surface card (fast, tactile, no BackdropFilter jank).
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.radius = 24, this.onTap, this.color, this.borderColor, this.elevated = true, this.tint});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final bool elevated;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final bg = color ?? Palette.surface;
    final body = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: tint != null
            ? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(bg, tint, 0.14)!, bg])
            : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [bg, Color.lerp(bg, Palette.surfaceAlt, 0.18)!]),
        border: Border.all(color: borderColor ?? Palette.border, width: 1),
        boxShadow: elevated
            ? [
                BoxShadow(color: Palette.ink.withValues(alpha: 0.055), blurRadius: 20, offset: const Offset(0, 8)),
                BoxShadow(color: Palette.ink.withValues(alpha: 0.03), blurRadius: 4, offset: const Offset(0, 2)),
              ]
            : null,
      ),
      padding: padding,
      child: child,
    );
    return onTap == null ? body : Pressable(onTap: onTap, child: body);
  }
}

/// Volumetric primary pill button (warm charcoal or terracotta).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onTap, this.icon, this.busy = false, this.height = 54, this.accent = false, this.danger = false, this.expand = true});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool busy;
  final double height;
  final bool accent;
  final bool danger;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !busy;
    final top = danger ? const Color(0xFFD55A50) : (accent ? const Color(0xFFE28566) : const Color(0xFF2D2B28));
    final bottom = danger ? Palette.danger : (accent ? Palette.accentDark : Palette.ink);
    final shadowColor = danger ? Palette.danger : (accent ? Palette.accentDark : Palette.ink);
    final btn = AnimatedOpacity(
      opacity: enabled ? 1 : .38,
      duration: const Duration(milliseconds: 180),
      child: Container(
        height: height,
        width: expand ? double.infinity : null,
        padding: EdgeInsets.symmetric(horizontal: expand ? 20 : 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, bottom]),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14), width: 1),
          boxShadow: enabled
              ? [
                  BoxShadow(color: shadowColor.withValues(alpha: 0.24), blurRadius: 16, offset: const Offset(0, 7)),
                  BoxShadow(color: shadowColor.withValues(alpha: 0.12), blurRadius: 3, offset: const Offset(0, 2)),
                ]
              : null,
        ),
        child: Row(mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
          if (busy) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Palette.surface)) else if (icon != null) Icon(icon, size: 18, color: Palette.surface),
          if (busy || icon != null) const SizedBox(width: 8),
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Manrope', fontSize: 14.5, fontWeight: FontWeight.w700, color: Palette.surface, letterSpacing: -0.1))),
        ]),
      ),
    );
    return Pressable(onTap: enabled ? onTap : null, scale: .975, child: btn);
  }
}

class SoftButton extends StatelessWidget {
  const SoftButton({super.key, required this.label, this.onTap, this.icon, this.expand = true, this.height = 50, this.color = Palette.ink});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool expand;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        radius: height / 2,
        elevated: false,
        color: Palette.surfaceAlt,
        borderColor: Palette.border,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        onTap: onTap,
        child: SizedBox(
          height: height - 2,
          width: expand ? double.infinity : null,
          child: Row(mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, size: 17, color: color), const SizedBox(width: 7)],
            Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Manrope', fontSize: 13.5, fontWeight: FontWeight.w700, color: color))),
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
    final c = color ?? Palette.accent;
    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.symmetric(horizontal: small ? 10 : 13, vertical: small ? 5.5 : 8.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: selected ? c.withValues(alpha: 0.14) : Palette.surface,
        border: Border.all(color: selected ? c.withValues(alpha: 0.45) : Palette.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: small ? 12 : 14, color: selected ? c : Palette.muted), const SizedBox(width: 5)],
        Text(label, style: TextStyle(fontFamily: 'Manrope', fontSize: small ? 11.5 : 12.5, fontWeight: FontWeight.w600, color: selected ? Palette.ink : Palette.muted)),
      ]),
    );
    return onTap == null ? child : Pressable(onTap: onTap, scale: .96, child: child);
  }
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.partner = Partner.a, this.size = 42, this.ring = false});
  final String name;
  final Partner partner;
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final bg = partner == Partner.a ? Palette.accentSoft : Palette.plumSoft;
    final fg = partner == Partner.a ? Palette.accentDark : Palette.plum;
    final inner = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: bg, border: Border.all(color: fg.withValues(alpha: 0.25), width: 1.2)),
      child: Text(initials(name), style: TextStyle(fontFamily: 'Manrope', fontSize: size * .34, fontWeight: FontWeight.w800, color: fg, letterSpacing: -0.3)),
    );
    if (!ring) return inner;
    return Container(padding: const EdgeInsets.all(2), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: fg.withValues(alpha: 0.55), width: 1.5)), child: inner);
  }
}

class CoupleAvatars extends StatelessWidget {
  const CoupleAvatars({super.key, required this.a, required this.b, this.size = 36});
  final String a;
  final String b;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size * 1.7,
        height: size,
        child: Stack(children: [
          Positioned(left: 0, child: _wrap(Avatar(name: a, partner: Partner.a, size: size))),
          Positioned(left: size * .7, child: _wrap(Avatar(name: b, partner: Partner.b, size: size))),
        ]),
      );

  Widget _wrap(Widget child) => Container(padding: const EdgeInsets.all(1.5), decoration: const BoxDecoration(color: Palette.surface, shape: BoxShape.circle), child: child);
}

class WarmField extends StatelessWidget {
  const WarmField({super.key, required this.controller, this.hint, this.label, this.maxLines = 1, this.minLines, this.onChanged, this.keyboardType, this.textInputAction, this.onSubmitted, this.autofocus = false, this.prefixIcon, this.textCapitalization = TextCapitalization.sentences});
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
        if (label != null) Padding(padding: const EdgeInsets.only(left: 4, bottom: 6), child: Text(label!, style: Theme.of(context).textTheme.labelSmall)),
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
          cursorColor: Palette.accent,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontFamily: 'Manrope', fontSize: 13.5, height: 1.4, color: Palette.faint, fontWeight: FontWeight.w400),
            filled: true,
            fillColor: Palette.surfaceAlt.withValues(alpha: 0.72),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 18, color: Palette.muted),
            prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 0),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: Palette.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: Palette.accent, width: 1.4)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
          ),
        ),
      ]);
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.headlineMedium)),
        ?trailing,
      ]);
}

class AiBadge extends StatelessWidget {
  const AiBadge({super.key, this.label = 'ИИ'});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), color: Palette.accentSoft, border: Border.all(color: Palette.accent.withValues(alpha: 0.3))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const SparkMark(size: 12),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontFamily: 'Manrope', fontSize: 11, fontWeight: FontWeight.w700, color: Palette.accentDark)),
        ]),
      );
}

class AiPanel extends StatelessWidget {
  const AiPanel({super.key, required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        radius: 24,
        padding: const EdgeInsets.all(16),
        tint: Palette.accent,
        borderColor: Palette.accent.withValues(alpha: 0.25),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const SparkMark(size: 18), const SizedBox(width: 9), Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)), ?trailing]),
          const SizedBox(height: 10),
          child,
        ]),
      );
}

class TypingDots extends StatefulWidget {
  const TypingDots({super.key, this.color = Palette.accent});
  final Color color;
  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat();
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
        const SparkMark(size: 22),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(text, style: const TextStyle(fontFamily: 'Manrope', fontSize: 13.5, fontWeight: FontWeight.w700, color: Palette.ink)),
          const SizedBox(height: 5),
          const TypingDots(),
        ])),
      ]);
}

class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Palette.bg,
        resizeToAvoidBottomInset: true,
        body: WarmCanvas(
          child: SafeArea(
            bottom: false,
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
                child: Row(children: [
                  SurfaceCard(
                    radius: 20,
                    elevated: false,
                    padding: EdgeInsets.zero,
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const SizedBox(width: 40, height: 40, child: Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: Palette.ink)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24))),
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
  const AppLogo({super.key, this.size = 36});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .32),
          color: Palette.ink,
          boxShadow: [BoxShadow(color: Palette.ink.withValues(alpha: 0.16), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Center(child: SparkMark(size: size * 0.56, color: Palette.accent)),
      );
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
      bottom: 100,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Palette.ink,
              boxShadow: [BoxShadow(color: Palette.ink.withValues(alpha: 0.22), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Row(children: [
              Icon(icon, size: 18, color: Palette.accent),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: const TextStyle(fontFamily: 'Manrope', fontSize: 13, fontWeight: FontWeight.w600, color: Palette.surface))),
            ]),
          ),
        ),
      ),
    ),
  );
  _toast = entry;
  overlay.insert(entry);
  _toastTimer = Timer(const Duration(milliseconds: 2200), () {
    if (_toast == entry) {
      if (entry.mounted) entry.remove();
      _toast = null;
    }
  });
}

Future<T?> showWarmSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Palette.ink.withValues(alpha: .36),
      elevation: 0,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Palette.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            border: Border(top: BorderSide(color: Palette.border)),
          ),
          child: SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .9),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Padding(padding: const EdgeInsets.only(top: 10, bottom: 6), child: Container(width: 40, height: 4, decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: Palette.border))),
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
      child: SurfaceCard(
        radius: 28,
        padding: const EdgeInsets.all(22),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(ctx).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(text, style: Theme.of(ctx).textTheme.bodyMedium),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: SoftButton(label: cancel, onTap: () => Navigator.pop(ctx, false))),
            const SizedBox(width: 10),
            Expanded(child: PrimaryButton(label: confirm, height: 50, danger: danger, accent: !danger, onTap: () => Navigator.pop(ctx, true))),
          ]),
        ]),
      ),
    ),
  );
  return result ?? false;
}

/// Share invite code or exchange sync code between partners' personal devices.
Future<void> showSyncSheet(BuildContext context) => showWarmSheet<void>(context, (ctx) => const _SyncSheet());

class _SyncSheet extends StatefulWidget {
  const _SyncSheet();
  @override
  State<_SyncSheet> createState() => _SyncSheetState();
}

class _SyncSheetState extends State<_SyncSheet> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Связь устройств', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 14),
        SurfaceCard(
          radius: 20,
          elevated: false,
          color: Palette.surfaceAlt,
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Код пары', style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 2),
                Text(store.d.coupleCode, style: const TextStyle(fontFamily: 'Manrope', fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 2, color: Palette.ink)),
              ]),
            ),
            Pill('Копировать', icon: Icons.copy_rounded, selected: true, onTap: () {
              Clipboard.setData(ClipboardData(text: store.d.coupleCode));
              showToast(context, 'Код пары скопирован');
            }),
          ]),
        ),
        const SizedBox(height: 12),
        SoftButton(
          label: 'Отправить данные партнёру',
          icon: Icons.ios_share_rounded,
          onTap: () {
            Clipboard.setData(ClipboardData(text: store.exportSyncCode()));
            showToast(context, 'Код обмена скопирован — отправьте партнёру');
          },
        ),
        const SizedBox(height: 16),
        WarmField(controller: _input, hint: 'Вставьте код обмена от партнёра', label: 'Принять обновление'),
        const SizedBox(height: 12),
        PrimaryButton(
          label: 'Синхронизировать',
          icon: Icons.sync_rounded,
          accent: true,
          onTap: () {
            if (_input.text.trim().isEmpty) return;
            final ok = store.importSyncCode(_input.text);
            if (ok) {
              Navigator.pop(context);
              showToast(context, 'Данные партнёра обновлены');
            } else {
              showToast(context, 'Неверный код обмена', icon: Icons.error_outline_rounded);
            }
          },
        ),
      ]),
    );
  }
}
