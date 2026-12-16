import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/diagnostics_service.dart';
import 'design/q_tales_tokens.dart';

/// The bottom navigation from the reference: four friendly tabs - Home,
/// Library, Games and Profile - on a white strip with a warm seam. The chosen
/// tab sits in a golden pill so a Grade 4 reader can see where they are at a
/// glance.
///
/// Progress is still reachable in one tap from Profile; nothing was removed.
class HubNav extends StatelessWidget {
  final int selected;
  const HubNav({super.key, this.selected = 0});

  static const _items = <_HubItem>[
    _HubItem(Icons.home_outlined, 'Home', '/stories'),
    _HubItem(Icons.menu_book_outlined, 'Library', '/library'),
    _HubItem(Icons.sports_esports_outlined, 'Games', '/games'),
    _HubItem(Icons.person_outline_rounded, 'Profile', '/profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: QTalesColors.warmBorder, width: 1.2)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14123456),
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _HubButton(
                    item: _items[i],
                    selected: selected == i,
                    onTap: () {
                      if (selected == i) return;
                      DiagnosticsService.instance.markTransition(
                        'hub.${_items[i].label.toLowerCase()}',
                      );
                      Navigator.pushReplacementNamed(
                        context,
                        _items[i].route,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HubItem {
  final IconData icon;
  final String label;
  final String route;
  const _HubItem(this.icon, this.label, this.route);
}

class _HubButton extends StatelessWidget {
  final _HubItem item;
  final bool selected;
  final VoidCallback onTap;

  const _HubButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? QTalesColors.sunnyInk
        : QTalesColors.inkMuted;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: QTalesMotion.quick,
              curve: QTalesMotion.enter,
              width: 44,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? QTalesColors.sunnySoft : Colors.transparent,
                borderRadius: BorderRadius.circular(QTalesRadius.pill),
                border: selected
                    ? Border.all(color: const Color(0xFFEBCB74), width: 1.2)
                    : null,
              ),
              child: Icon(item.icon, size: 21, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: QTalesType.caption.copyWith(
                fontSize: 10.5,
                letterSpacing: 0.1,
                color: color,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A decorative flourish used on storybook headers.
class GoldenSeam extends StatelessWidget {
  final double width;
  const GoldenSeam({super.key, this.width = 64});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: 6,
    child: CustomPaint(painter: _SeamPainter()),
  );
}

class _SeamPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final path = Path()
      ..moveTo(0, y)
      ..cubicTo(
        size.width * 0.3,
        y - 3,
        size.width * 0.7,
        y + 3,
        size.width,
        y,
      );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = QTalesColors.gold,
    );
    canvas.drawCircle(
      Offset(size.width, y),
      2.6,
      Paint()..color = QTalesColors.goldBright,
    );
  }

  @override
  bool shouldRepaint(covariant _SeamPainter oldDelegate) => false;
}

/// A small painted leaf badge used next to titles.
class LeafBadge extends StatelessWidget {
  final double size;
  final Color color;

  const LeafBadge({super.key, this.size = 26, this.color = QTalesColors.leaf});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _LeafBadgePainter(color)),
  );
}

class _LeafBadgePainter extends CustomPainter {
  final Color color;
  const _LeafBadgePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(s * 0.5, s * 0.55);
    final leaf = Path()
      ..moveTo(center.dx, center.dy - s * 0.45)
      ..quadraticBezierTo(
        center.dx + s * 0.42,
        center.dy - s * 0.18,
        center.dx + s * 0.06,
        center.dy + s * 0.36,
      )
      ..quadraticBezierTo(
        center.dx - s * 0.34,
        center.dy + s * 0.08,
        center.dx,
        center.dy - s * 0.45,
      )
      ..close();
    canvas.drawPath(leaf, Paint()..color = color);
    canvas.drawPath(
      Path()
        ..moveTo(center.dx - s * 0.02, center.dy - s * 0.36)
        ..quadraticBezierTo(
          center.dx + s * 0.10,
          center.dy,
          center.dx + s * 0.05,
          center.dy + s * 0.30,
        ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, s * 0.06)
        ..color = QTalesColors.skyHaze.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(covariant _LeafBadgePainter oldDelegate) =>
      oldDelegate.color != color;
}
