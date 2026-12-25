import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'models.dart';
import 'ui.dart';

/// Claude-inspired warm organic 8-ray spark mark.
class SparkMark extends StatelessWidget {
  const SparkMark({super.key, this.size = 20, this.color = Palette.accent});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _SparkPainter(color)),
      );
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.46;
    final p = Paint()
      ..color = color
      ..strokeWidth = size.shortestSide * 0.115
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 8;
      final len = i.isEven ? r : r * 0.72;
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * r * 0.22, c.dy + math.sin(a) * r * 0.22),
        Offset(c.dx + math.cos(a) * len, c.dy + math.sin(a) * len),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparkPainter old) => old.color != color;
}

/// Editorial illustration for Welcome & onboarding slides.
class CoupleSceneArt extends StatelessWidget {
  const CoupleSceneArt({super.key, this.size = 220, this.variant = 0});
  final double size;
  final int variant;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: SizedBox(
          width: size,
          height: size * 0.86,
          child: CustomPaint(painter: _ScenePainter(variant)),
        ),
      );
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.variant);
  final int variant;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cx = w * 0.5, cy = h * 0.52;

    // Warm paper halo + soft ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.84), width: w * 0.62, height: h * 0.09),
      Paint()..color = Palette.ink.withValues(alpha: 0.05),
    );
    canvas.drawCircle(
      Offset(cx, cy),
      w * 0.37,
      Paint()..color = Palette.surfaceAlt,
    );
    canvas.drawCircle(
      Offset(cx, cy),
      w * 0.37,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Palette.border,
    );

    if (variant == 0) {
      // Two warm overlapping organic spheres (Consonance) + botanical leaf & spark
      _drawLeaf(canvas, Offset(w * 0.22, h * 0.74), -0.55, w * 0.16, Palette.sage.withValues(alpha: 0.72));
      _drawLeaf(canvas, Offset(w * 0.78, h * 0.72), 0.65, w * 0.14, Palette.ochre.withValues(alpha: 0.55));

      // Left sphere (Partner A - terracotta)
      _drawOrb(canvas, Offset(w * 0.40, h * 0.53), w * 0.20, const [Color(0xFFE79A7E), Palette.accent]);
      // Right sphere (Partner B - warm plum/slate)
      _drawOrb(canvas, Offset(w * 0.61, h * 0.49), w * 0.18, const [Color(0xFF9C8FBD), Palette.plum]);

      // Intersection glow
      canvas.drawCircle(
        Offset(w * 0.505, h * 0.51),
        w * 0.085,
        Paint()..color = Colors.white.withValues(alpha: 0.28),
      );

      // Editorial connecting arc
      final arc = Path()
        ..moveTo(w * 0.25, h * 0.35)
        ..quadraticBezierTo(w * 0.50, h * 0.16, w * 0.76, h * 0.33);
      canvas.drawPath(
        arc,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = Palette.ink.withValues(alpha: 0.16),
      );

      // Floating Claude spark
      canvas.save();
      canvas.translate(w * 0.50 - w * 0.06, h * 0.19 - w * 0.06);
      const _SparkPainter(Palette.accent).paint(canvas, Size.square(w * 0.12));
      canvas.restore();
    } else if (variant == 1) {
      // Reflection & AI understanding: layered warm cards + spark
      final cardPaint = Paint()..color = Palette.surface;
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = Palette.border;

      canvas.save();
      canvas.translate(cx - w * 0.09, cy + h * 0.02);
      canvas.rotate(-0.14);
      final r1 = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w * 0.36, height: h * 0.44), Radius.circular(w * 0.06));
      canvas.drawRRect(r1.shift(const Offset(0, 6)), Paint()..color = Palette.ink.withValues(alpha: 0.06));
      canvas.drawRRect(r1, cardPaint);
      canvas.drawRRect(r1, stroke);
      _drawLines(canvas, w * 0.12, h * 0.08, Palette.accent);
      canvas.restore();

      canvas.save();
      canvas.translate(cx + w * 0.10, cy - h * 0.02);
      canvas.rotate(0.11);
      final r2 = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w * 0.36, height: h * 0.44), Radius.circular(w * 0.06));
      canvas.drawRRect(r2.shift(const Offset(0, 8)), Paint()..color = Palette.ink.withValues(alpha: 0.08));
      canvas.drawRRect(r2, cardPaint);
      canvas.drawRRect(r2, stroke);
      _drawLines(canvas, w * 0.12, h * 0.08, Palette.sage);
      canvas.restore();

      canvas.save();
      canvas.translate(cx - w * 0.07, cy - w * 0.07);
      canvas.drawCircle(Offset(w * 0.07, w * 0.07), w * 0.085, Paint()..color = Palette.ink);
      const _SparkPainter(Palette.surface).paint(canvas, Size.square(w * 0.14));
      canvas.restore();
    } else {
      // Harmony & Agreements: warm vessel + blooming botanical + verified badge
      _drawLeaf(canvas, Offset(cx - w * 0.06, cy + h * 0.12), -0.45, w * 0.22, Palette.sage);
      _drawLeaf(canvas, Offset(cx + w * 0.06, cy + h * 0.10), 0.48, w * 0.20, Palette.accent.withValues(alpha: 0.85));
      _drawLeaf(canvas, Offset(cx, cy + h * 0.06), 0.02, w * 0.18, Palette.ochre.withValues(alpha: 0.78));

      // Warm charcoal semicircle bowl
      final bowl = Rect.fromCenter(center: Offset(cx, cy + h * 0.12), width: w * 0.36, height: w * 0.26);
      canvas.drawArc(bowl, 0, math.pi, true, Paint()..color = Palette.ink);
      canvas.drawLine(
        Offset(cx - w * 0.18, cy + h * 0.12),
        Offset(cx + w * 0.18, cy + h * 0.12),
        Paint()
          ..color = Palette.surface.withValues(alpha: 0.3)
          ..strokeWidth = 1.5,
      );
    }

    // Minimal geometric accents
    canvas.drawCircle(Offset(w * 0.18, h * 0.26), w * 0.016, Paint()..color = Palette.accent.withValues(alpha: 0.65));
    canvas.drawCircle(Offset(w * 0.83, h * 0.30), w * 0.012, Paint()..color = Palette.sage.withValues(alpha: 0.65));
    canvas.drawCircle(Offset(w * 0.81, h * 0.74), w * 0.014, Paint()..color = Palette.ochre.withValues(alpha: 0.6));
  }

  void _drawOrb(Canvas canvas, Offset c, double r, List<Color> colors) {
    canvas.drawCircle(c + const Offset(0, 8), r * 0.94, Paint()..color = colors.last.withValues(alpha: 0.18));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors)
            .createShader(Rect.fromCircle(center: c, radius: r)),
    );
    // Subtle specular rim
    canvas.drawCircle(
      c - Offset(r * 0.26, r * 0.26),
      r * 0.28,
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );
  }

  void _drawLeaf(Canvas canvas, Offset base, double angle, double len, Color color) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);
    final p = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-len * 0.42, -len * 0.52, 0, -len)
      ..quadraticBezierTo(len * 0.42, -len * 0.52, 0, 0);
    canvas.drawPath(p, Paint()..color = color);
    canvas.drawLine(
      Offset.zero,
      Offset(0, -len * 0.82),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..strokeWidth = 1.2,
    );
    canvas.restore();
  }

  void _drawLines(Canvas canvas, double hw, double hh, Color accent) {
    canvas.drawCircle(Offset(-hw * 0.55, -hh * 1.4), hw * 0.22, Paint()..color = accent.withValues(alpha: 0.22));
    canvas.drawCircle(Offset(-hw * 0.55, -hh * 1.4), hw * 0.10, Paint()..color = accent);
    final lp = Paint()
      ..color = Palette.ink.withValues(alpha: 0.16)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(-hw * 0.72, -hh * 0.4), Offset(hw * 0.65, -hh * 0.4), lp);
    canvas.drawLine(Offset(-hw * 0.72, hh * 0.3), Offset(hw * 0.40, hh * 0.3), lp);
    canvas.drawLine(Offset(-hw * 0.72, hh * 1.0), Offset(hw * 0.52, hh * 1.0), lp);
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => old.variant != variant;
}

/// Sculptural volumetric harmony ring with overlapping partner warmth.
class HarmonyVisual extends StatelessWidget {
  const HarmonyVisual({super.key, required this.value, this.size = 104, this.label = 'созвучие'});
  final int value;
  final double size;
  final String label;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value / 100),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (_, v, _) => SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _HarmonyPainter(v),
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(
                    '${(v * 100).round()}%',
                    style: TextStyle(
                      fontFamily: 'Cormorant',
                      fontSize: size * 0.33,
                      fontWeight: FontWeight.w700,
                      color: Palette.ink,
                      height: 0.92,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: size * 0.095,
                      fontWeight: FontWeight.w600,
                      color: Palette.muted,
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}

class _HarmonyPainter extends CustomPainter {
  const _HarmonyPainter(this.v);
  final double v;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final stroke = size.shortestSide * 0.075;
    final r = (size.shortestSide - stroke) / 2;

    // Soft inner recessed warm circle
    canvas.drawCircle(c, r - stroke * 0.55, Paint()..color = Palette.surfaceAlt.withValues(alpha: 0.7));

    // Track
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = Palette.border,
    );

    // Active warm terracotta-to-sage arc
    final rect = Rect.fromCircle(center: c, radius: r);
    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        colors: [Palette.accent, Palette.ochre, Palette.sage, Palette.accent],
        transform: GradientRotation(-math.pi / 2),
      ).createShader(rect);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * v.clamp(0.02, 1.0), false, fg);
  }

  @override
  bool shouldRepaint(covariant _HarmonyPainter old) => (old.v - v).abs() > 0.002;
}

/// Compact visual 5-step flow bar matching the couple dialogue cycle.
class FlowRail extends StatelessWidget {
  const FlowRail({super.key, required this.stage});
  final TopicStage stage;

  static const _icons = [
    Icons.layers_outlined,
    Icons.psychology_alt_outlined,
    Icons.auto_awesome_outlined,
    Icons.record_voice_over_outlined,
    Icons.handshake_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final current = stage.index;
    return Row(
      children: [
        for (var i = 0; i < TopicStage.values.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == current
                        ? Palette.ink
                        : (i < current ? Palette.accentSoft : Palette.surfaceAlt),
                    border: Border.all(
                      color: i == current
                          ? Palette.ink
                          : (i < current ? Palette.accent.withValues(alpha: 0.45) : Palette.border),
                    ),
                    boxShadow: i == current
                        ? [BoxShadow(color: Palette.ink.withValues(alpha: 0.18), blurRadius: 10, offset: const Offset(0, 4))]
                        : null,
                  ),
                  child: Icon(
                    i < current ? Icons.check_rounded : _icons[i],
                    size: 14,
                    color: i == current ? Palette.surface : (i < current ? Palette.accent : Palette.faint),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  TopicStage.values[i].shortLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 9.5,
                    fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
                    color: i == current ? Palette.ink : (i < current ? Palette.accent : Palette.faint),
                  ),
                ),
              ],
            ),
          ),
          if (i < TopicStage.values.length - 1)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  color: i < current ? Palette.accent.withValues(alpha: 0.55) : Palette.border,
                ),
              ),
            ),
        ],
      ],
    );
  }
}
