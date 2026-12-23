import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';

/// Liquid-glass design primitives for the UI refresh.
///
/// Glass discipline: [GlassSurface] (backdrop blur) is only for
/// floating/featured surfaces -- sidebar, stat cards, dialogs,
/// menus, the auth card. Data surfaces (tables, long lists) use
/// [panelDecoration]: near-solid, readable, no blur cost.

bool _reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// Soft aurora wash behind the whole app: stacked radial gradients
/// (cheap, no shader). Light mode reads indigo/amber; dark mode
/// reads navy with indigo/cyan/amber glows.
class AuroraBackground extends StatelessWidget {
  const AuroraBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.background),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _wash(
            colors.auroraIndigo,
            dark ? 0.30 : 0.42,
            const Alignment(-1.1, -1.2),
            1.15,
          ),
          _wash(
            colors.auroraCyan,
            dark ? 0.34 : 0.30,
            const Alignment(1.2, -0.7),
            0.95,
          ),
          _wash(
            colors.auroraAmber,
            dark ? 0.26 : 0.34,
            const Alignment(0.9, 1.25),
            1.05,
          ),
          _wash(
            colors.auroraIndigo,
            dark ? 0.30 : 0.22,
            const Alignment(-1.2, 1.1),
            0.9,
          ),
          child,
        ],
      ),
    );
  }

  Widget _wash(Color color, double alpha, Alignment center, double radius) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: center,
          radius: radius,
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

/// Near-solid panel decoration for data surfaces: translucent
/// enough to sit on the aurora, solid enough to read, hairline
/// border, layered soft shadow, bright top edge in light mode.
BoxDecoration panelDecoration(
  BuildContext context, {
  double radius = 20,
  Color? borderColor,
  bool glow = false,
}) {
  final colors = context.colors;
  final dark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: colors.panel,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor ?? colors.glassBorder),
    boxShadow: [
      BoxShadow(
        color: dark
            ? Colors.black.withValues(alpha: 0.35)
            : colors.glow.withValues(alpha: 0.08),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
      if (glow)
        BoxShadow(
          color: colors.glow.withValues(alpha: dark ? 0.45 : 0.22),
          blurRadius: 28,
          spreadRadius: -4,
          offset: const Offset(0, 8),
        ),
    ],
  );
}

/// Frosted glass surface with backdrop blur, gradient tint, bright
/// top edge highlight and hairline border.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.padding,
    this.radius = 24,
    this.blur = 18,
    this.glow = false,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final double blur;
  final bool glow;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: dark
                ? Colors.black.withValues(alpha: 0.40)
                : colors.glow.withValues(alpha: 0.12),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
          if (glow)
            BoxShadow(
              color: colors.glow.withValues(alpha: dark ? 0.50 : 0.25),
              blurRadius: 34,
              spreadRadius: -4,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.glass.withValues(
                    alpha: (colors.glass.a + (dark ? 0.05 : 0.14)).clamp(0, 1),
                  ),
                  colors.glass,
                ],
              ),
              borderRadius: borderRadius,
              border: Border.all(color: borderColor ?? colors.glassBorder),
            ),
            child: Stack(
              children: [
                // Bright top edge: the liquid-glass tell.
                Positioned(
                  top: 0,
                  left: radius * 0.7,
                  right: radius * 0.7,
                  child: Container(
                    height: 1.2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: dark ? 0.45 : 0.9),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(padding: padding ?? EdgeInsets.zero, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Subtle hover lift for cards (mouse only; respects
/// reduce-motion).
class HoverLift extends StatefulWidget {
  const HoverLift({super.key, required this.child});

  final Widget child;

  @override
  State<HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<HoverLift> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reduce = _reduceMotion(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(
          0,
          _hovered && !reduce ? -3 : 0,
          0,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Counts up to the numeric part of [value] (e.g. "12,480 EGP" or
/// "47"), keeping any prefix/suffix. Non-numeric values render
/// as-is. Respects reduce-motion.
class CountUpText extends StatelessWidget {
  const CountUpText(this.value, {super.key, this.style});

  final String value;
  final TextStyle? style;

  static final _numberPattern = RegExp(r'[\d,]+(?:\.\d+)?');

  @override
  Widget build(BuildContext context) {
    final match = _numberPattern.firstMatch(value);
    final target = match == null
        ? null
        : double.tryParse(match.group(0)!.replaceAll(',', ''));
    if (match == null || target == null || _reduceMotion(context)) {
      return Text(value, style: style);
    }
    final decimals = match.group(0)!.contains('.')
        ? match.group(0)!.split('.').last.length
        : 0;
    String format(double v) {
      final fixed = v.toStringAsFixed(decimals);
      final parts = fixed.split('.');
      final grouped = parts.first.replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (m) => '${m[1]},',
      );
      return decimals == 0 ? grouped : '$grouped.${parts.last}';
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, current, _) {
        final text = value.replaceRange(
          match.start,
          match.end,
          format(current),
        );
        return Text(text, style: style);
      },
    );
  }
}

/// Tiny hand-drawn sparkline (no chart dependency). [values] are
/// real series values; fewer than two points renders nothing.
class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.values,
    this.color,
    this.height = 36,
  });

  final List<double> values;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return SizedBox(height: height);
    final lineColor = color ?? context.colors.accent;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(
          values: values,
          color: lineColor,
          textDirection: Directionality.of(context),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.values,
    required this.color,
    required this.textDirection,
  });

  final List<double> values;
  final Color color;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final maxValue = values.fold(0.0, math.max);
    final minValue = values.fold(double.infinity, math.min);
    final range = (maxValue - minValue).abs() < 0.001
        ? 1.0
        : maxValue - minValue;
    final rtl = textDirection == TextDirection.rtl;
    Offset point(int i) {
      final t = i / (values.length - 1);
      final x = (rtl ? 1 - t : t) * size.width;
      final y =
          size.height -
          3 -
          ((values[i] - minValue) / range) * (size.height - 6);
      return Offset(x, y);
    }

    final line = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(point(i).dx, point(i).dy);
    }
    final area = Path.from(line)
      ..lineTo(point(values.length - 1).dx, size.height)
      ..lineTo(point(0).dx, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.32),
            color.withValues(alpha: 0.02),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(point(values.length - 1), 3.2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.values != values ||
      old.color != color ||
      old.textDirection != textDirection;
}

/// Status pill: soft tint in light mode, neon tint + hairline
/// border + faint glow in dark mode. Text keeps full contrast:
/// the label color is darkened in light mode when needed.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = dark
        ? Color.lerp(color, Colors.white, 0.25)!
        : Color.lerp(color, Colors.black, 0.28)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: dark ? 0.20 : 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: dark ? 0.55 : 0.30)),
        boxShadow: dark
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 10,
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: labelColor, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Designed empty state: glass medallion icon + message.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassSurface(
              radius: 999,
              blur: 10,
              padding: const EdgeInsets.all(16),
              child: Icon(icon, size: 30, color: colors.textAccent),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (action != null) ...[const SizedBox(height: 14), action!],
          ],
        ),
      ),
    );
  }
}

/// Designed loading state: spinner in a glass medallion.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 64),
      child: Center(
        child: GlassSurface(
          radius: 999,
          blur: 10,
          padding: EdgeInsets.all(20),
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      ),
    );
  }
}

/// Designed error state keeping the (truncated) failure detail
/// visible, as every section already did.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 64),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: GlassSurface(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off_outlined, size: 44, color: colors.error),
                const SizedBox(height: 14),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: colors.textPrimary),
                ),
                const SizedBox(height: 18),
                FilledButton(onPressed: onRetry, child: Text(retryLabel)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
