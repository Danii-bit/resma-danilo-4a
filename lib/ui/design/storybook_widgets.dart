/// Shared storybook surfaces.
///
/// Every screen in Q-Tales builds its layout from these pieces so the app
/// reads as one illustrated world instead of a collection of Material forms.
/// Nothing here paints a bitmap: the decoration is drawn with the same canvas
/// primitives the map and the characters use, so it costs no extra assets.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'q_tales_tokens.dart';

/// Wraps a child and gives it a small, tactile press response.
class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final double radius;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.965,
    this.radius = QTalesRadius.lg,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final scale = (!reduce && _down) ? widget.pressedScale : 1.0;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null
          ? null
          : (_) => setState(() => _down = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) => setState(() => _down = false),
      onTapCancel: widget.onTap == null
          ? null
          : () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: scale,
        duration: QTalesMotion.instant,
        curve: QTalesMotion.enter,
        child: widget.child,
      ),
    );
  }
}

/// The app's card: cool paper, a soft edge, a gentle shadow and an optional
/// painted corner flourish.
class StorybookCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final bool ornament;
  final List<BoxShadow>? shadows;

  const StorybookCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(QTalesSpace.lg),
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = QTalesRadius.lg,
    this.ornament = true,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(
      color: borderColor ?? QTalesColors.border,
      width: QTalesMetrics.borderWidth,
    );
    final surface = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadows ?? QTalesShadow.card,
      ),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: color ?? QTalesColors.card,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: side,
        ),
        child: Stack(
          children: [
            if (ornament)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _PaperOrnamentPainter()),
                ),
              ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
    if (onTap == null) return surface;
    return PressableScale(onTap: onTap, child: surface);
  }
}

/// A faint paper texture: a cool wash, a pressed edge and a small compass
/// spark in the top-right corner. Painted once, never animated.
class _PaperOrnamentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final wash = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.97),
          QTalesColors.paperDeep.withValues(alpha: 0.42),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, wash);

    // A restrained gold compass spark: four points and a pale outer point.
    final c = Offset(size.width - 20, 18);
    final spark = Path()
      ..moveTo(c.dx, c.dy - 7)
      ..quadraticBezierTo(c.dx + 1.4, c.dy - 1.4, c.dx + 7, c.dy)
      ..quadraticBezierTo(c.dx + 1.4, c.dy + 1.4, c.dx, c.dy + 7)
      ..quadraticBezierTo(c.dx - 1.4, c.dy + 1.4, c.dx - 7, c.dy)
      ..quadraticBezierTo(c.dx - 1.4, c.dy - 1.4, c.dx, c.dy - 7)
      ..close();
    canvas.drawPath(
      spark,
      Paint()..color = QTalesColors.gold.withValues(alpha: 0.30),
    );
    canvas.drawCircle(
      c,
      2.1,
      Paint()..color = QTalesColors.goldDeep.withValues(alpha: 0.32),
    );

    canvas.drawLine(
      const Offset(0, 0),
      Offset(size.width, 0),
      Paint()
        ..color = QTalesColors.warmBorder.withValues(alpha: 0.75)
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _PaperOrnamentPainter oldDelegate) => false;
}

/// A round, raised icon action used in storybook headers and toolbars.
///
/// The painted circle is 42 px so it stays light beside a title; the tappable
/// box is 48 px, meeting the touch-target rule without making the header
/// visually heavy.
class StorybookIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? background;
  final Color? foreground;
  final double size;

  const StorybookIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.background,
    this.foreground,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: enabled
            ? (background ?? QTalesColors.surfaceMuted)
            : QTalesColors.lockedSoft,
        shape: BoxShape.circle,
        border: Border.all(
          color: enabled ? QTalesColors.border : QTalesColors.lockedSoft,
          width: 1.3,
        ),
        boxShadow: enabled ? QTalesShadow.pressed : null,
      ),
      child: Icon(
        icon,
        size: 21,
        color: enabled
            ? (foreground ?? QTalesColors.primary)
            : QTalesColors.inkMuted,
      ),
    );

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: tooltip,
        child: PressableScale(
          onTap: onPressed,
          pressedScale: 0.92,
          radius: QTalesRadius.pill,
          child: SizedBox(
            width: QTalesMetrics.touchTarget,
            height: QTalesMetrics.touchTarget,
            child: Center(child: circle),
          ),
        ),
      ),
    );
  }
}

/// One compact, illustrated option row.
///
/// Profile actions and settings use this instead of bare `ListTile`s so an
/// option always reads the same way: a coloured icon tile, a short title, an
/// optional one-line explanation and a chevron.
class StorybookActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color accent;
  final Widget? trailing;

  const StorybookActionRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.accent = QTalesColors.primary,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(QTalesRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: QTalesSpace.md,
          vertical: QTalesSpace.sm + 1,
        ),
        child: Row(
          children: [
            StorybookIconTile(
              icon: icon,
              foreground: accent,
              background: accent.withValues(alpha: 0.12),
              size: 40,
            ),
            const SizedBox(width: QTalesSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: QTalesType.titleSmall.copyWith(
                      fontSize: 15,
                      color: QTalesColors.inkStrong,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: QTalesType.caption.copyWith(
                          color: QTalesColors.inkMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: QTalesColors.inkMuted,
              ),
          ],
        ),
      ),
    ),
  );
}

/// A section title with a hand-drawn underline.
class StorybookSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const StorybookSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
            ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  subtitle!,
                  style: QTalesType.caption.copyWith(
                    color: QTalesColors.inkMuted,
                  ),
                ),
              ),
            const SizedBox(height: QTalesSpace.xs),
            Container(
              height: 3,
              width: 58,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [QTalesColors.primary, QTalesColors.gold],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
      ?trailing,
    ],
  );
}

/// A rounded tile that carries an icon without shouting.
///
/// Used by premium headers, status cards and sheets across the app.
class StorybookIconTile extends StatelessWidget {
  final IconData icon;
  final Color foreground;
  final Color background;
  final double size;

  const StorybookIconTile({
    super.key,
    required this.icon,
    required this.foreground,
    required this.background,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(QTalesRadius.md),
      border: Border.all(color: foreground.withValues(alpha: 0.22), width: 1.2),
    ),
    child: Icon(icon, size: size * 0.48, color: foreground),
  );
}

/// A small rounded tag used for statuses, skills and categories.
class StorybookPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color? background;
  final IconData? icon;

  const StorybookPill({
    super.key,
    required this.label,
    this.color = QTalesColors.ink,
    this.background,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: icon == null ? 10 : 8,
      vertical: 5,
    ),
    decoration: BoxDecoration(
      color: background ?? color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(QTalesRadius.pill),
      border: Border.all(color: color.withValues(alpha: 0.35), width: 1.2),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          style: QTalesType.caption.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

/// An answer option in an activity or a mini-game.
///
/// Shows one clear state at a time: idle, selected, correct or wrong.
class StorybookOptionCard extends StatelessWidget {
  final String label;
  final bool selected;
  final bool? correct;
  final VoidCallback? onTap;
  final Widget? leading;
  final bool enabled;

  const StorybookOptionCard({
    super.key,
    required this.label,
    this.onTap,
    this.selected = false,
    this.correct,
    this.leading,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    Color border = QTalesColors.border;
    Color fill = Colors.white;
    Color text = QTalesColors.ink;
    Color? accent;

    if (correct == true) {
      border = QTalesColors.success;
      fill = QTalesColors.successSoft;
      accent = QTalesColors.success;
    } else if (correct == false) {
      border = QTalesColors.danger;
      fill = QTalesColors.dangerSoft;
      accent = QTalesColors.danger;
    } else if (selected) {
      border = QTalesColors.primary;
      fill = QTalesColors.primarySoft;
      accent = QTalesColors.primary;
    }

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: PressableScale(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: QTalesMotion.quick,
          curve: QTalesMotion.enter,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(QTalesRadius.md),
            border: Border.all(
              color: border,
              width: selected || correct != null ? 2.2 : 1.4,
            ),
            boxShadow: selected || correct != null
                ? QTalesShadow.pressed
                : QTalesShadow.card,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: QTalesSpace.lg,
            vertical: QTalesSpace.lg,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: QTalesSpace.md),
              ],
              Expanded(
                child: Text(
                  label,
                  style: QTalesType.body.copyWith(
                    color: text,
                    fontWeight: selected || correct != null
                        ? FontWeight.w700
                        : FontWeight.w600,
                  ),
                ),
              ),
              if (accent != null)
                Icon(
                  correct == true
                      ? Icons.check_circle_rounded
                      : correct == false
                      ? Icons.cancel_rounded
                      : Icons.radio_button_checked_rounded,
                  color: accent,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A painted progress rail with a golden fill.
class StorybookProgressRail extends StatelessWidget {
  final double value;
  final double height;

  /// The fill colour. The default is the storybook gold; the progress
  /// dashboard uses green for a skill that is already strong.
  final Color color;

  const StorybookProgressRail({
    super.key,
    required this.value,
    this.height = 10,
    this.color = QTalesColors.goldBright,
  });

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(height),
    child: SizedBox(
      height: height,
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: QTalesColors.parchment,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    ),
  );
}

/// Reward stars: filled, empty or locked.
class StorybookStars extends StatelessWidget {
  final int filled;
  final int total;
  final double size;

  const StorybookStars({
    super.key,
    required this.filled,
    this.total = 5,
    this.size = 18,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < total; i++)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1.5),
          child: Icon(
            i < filled ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: i < filled
                ? QTalesColors.goldBright
                : QTalesColors.inkMuted.withValues(alpha: 0.45),
          ),
        ),
    ],
  );
}

/// A friendly empty state.
class StorybookEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const StorybookEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(QTalesSpace.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: QTalesColors.skyHaze,
              shape: BoxShape.circle,
              border: Border.all(color: QTalesColors.border, width: 1.6),
            ),
            child: Icon(icon, size: 34, color: QTalesColors.primary),
          ),
          const SizedBox(height: QTalesSpace.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkMuted),
          ),
          if (action != null) ...[
            const SizedBox(height: QTalesSpace.lg),
            action!,
          ],
        ],
      ),
    ),
  );
}

/// A centred, illustrated modal used for the app's important feedback.
///
/// Replaces the stock `AlertDialog`: dimmed backdrop, paper card, soft
/// entrance, and a clear action row.
class StorybookDialog extends StatelessWidget {
  final String? title;
  final Widget child;
  final List<Widget> actions;
  final IconData? icon;
  final Color? accent;

  const StorybookDialog({
    super.key,
    this.title,
    required this.child,
    this.actions = const [],
    this.icon,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final tone = accent ?? QTalesColors.primary;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: QTalesSpace.xl,
        vertical: QTalesSpace.xxl,
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduce ? 1 : 0.86, end: 1),
        duration: reduce ? Duration.zero : QTalesMotion.standard,
        curve: QTalesMotion.emphasized,
        builder: (context, t, child) => Transform.scale(
          scale: t,
          alignment: Alignment.center,
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 420,
            maxHeight: MediaQuery.sizeOf(context).height * 0.78,
          ),
          child: StorybookCard(
            ornament: false,
            radius: QTalesRadius.xl,
            padding: const EdgeInsets.fromLTRB(
              QTalesSpace.xl,
              QTalesSpace.xl,
              QTalesSpace.xl,
              QTalesSpace.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (icon != null) ...[
                  Center(
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: tone.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: tone.withValues(alpha: 0.35),
                          width: 1.6,
                        ),
                      ),
                      child: Icon(icon, color: tone, size: 30),
                    ),
                  ),
                  const SizedBox(height: QTalesSpace.md),
                ],
                if (title != null) ...[
                  Text(
                    title!,
                    textAlign: TextAlign.center,
                    style: QTalesType.headline.copyWith(
                      fontSize: 22,
                      color: QTalesColors.inkStrong,
                    ),
                  ),
                  const SizedBox(height: QTalesSpace.md),
                ],
                Flexible(child: SingleChildScrollView(child: child)),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: QTalesSpace.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(width: QTalesSpace.sm),
                        actions[i],
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a [StorybookDialog] with the shared dimmed backdrop.
Future<T?> showStorybookDialog<T>({
  required BuildContext context,
  String? title,
  required WidgetBuilder builder,
  List<Widget> actions = const [],
  IconData? icon,
  Color? accent,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: QTalesColors.inkStrong.withValues(alpha: 0.58),
    builder: (ctx) => StorybookDialog(
      title: title,
      icon: icon,
      accent: accent,
      actions: actions,
      child: Builder(builder: builder),
    ),
  );
}

/// A golden ribbon banner used for headlines.
class StorybookRibbon extends StatelessWidget {
  final String label;
  final Color color;

  const StorybookRibbon({
    super.key,
    required this.label,
    this.color = QTalesColors.primary,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RibbonPainter(color),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: QTalesType.label.copyWith(
          color: Colors.white,
          letterSpacing: 1.1,
          fontSize: 12,
        ),
      ),
    ),
  );
}

class _RibbonPainter extends CustomPainter {
  final Color color;
  const _RibbonPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(10, 0)
      ..lineTo(size.width - 10, 0)
      ..lineTo(size.width, size.height * 0.5)
      ..lineTo(size.width - 10, size.height)
      ..lineTo(10, size.height)
      ..lineTo(0, size.height * 0.5)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color, Colors.white, 0.18)!,
            Color.lerp(color, Colors.black, 0.12)!,
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.30),
    );
  }

  @override
  bool shouldRepaint(covariant _RibbonPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// A soft painted glow used behind important elements.
class SoftGlow extends StatelessWidget {
  final Color color;
  final double radius;
  final double strength;
  final Widget child;

  const SoftGlow({
    super.key,
    this.color = QTalesColors.goldSoft,
    this.radius = 60,
    this.strength = 0.45,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: strength),
          blurRadius: radius,
          spreadRadius: radius * 0.35,
        ),
      ],
    ),
    child: child,
  );
}

/// A decorative illustrated corner for a page: a painted sprig of leaves.
class LeafSprig extends StatelessWidget {
  final double size;
  final Color color;

  const LeafSprig({super.key, this.size = 28, this.color = QTalesColors.leaf});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _SprigPainter(color)),
  );
}

class _SprigPainter extends CustomPainter {
  final Color color;
  const _SprigPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final stem = Paint()
      ..color = QTalesColors.bark
      ..strokeWidth = math.max(1.2, s * 0.05)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(s * 0.5, s)
      ..quadraticBezierTo(s * 0.35, s * 0.55, s * 0.55, s * 0.08);
    canvas.drawPath(path, stem);
    for (var i = 0; i < 3; i++) {
      final t = 0.25 + i * 0.24;
      final p = Offset(
        s * (0.5 - 0.12 * math.sin(t * math.pi * 2)),
        s * (1 - t),
      );
      final leaf = Path()
        ..moveTo(p.dx, p.dy)
        ..quadraticBezierTo(
          p.dx - s * 0.30,
          p.dy - s * 0.10,
          p.dx - s * 0.02,
          p.dy - s * 0.30,
        )
        ..quadraticBezierTo(p.dx + s * 0.16, p.dy - s * 0.14, p.dx, p.dy)
        ..close();
      canvas.drawPath(leaf, Paint()..color = color.withValues(alpha: 0.85));
    }
  }

  @override
  bool shouldRepaint(covariant _SprigPainter oldDelegate) =>
      oldDelegate.color != color;
}
