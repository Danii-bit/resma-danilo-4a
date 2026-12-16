/// The reference-style building blocks.
///
/// The supplied 4x4 design uses one visual grammar everywhere: a compact white
/// header with a little illustration, pale rounded cards with a thin warm
/// border, a numbered circle, a bold short title, a chevron, and a big friendly
/// action button. These widgets are that grammar, so every screen can be
/// recomposed without inventing a new look per page.
library;

import 'package:flutter/material.dart';

import '../art/storybook_scenes.dart';
import 'q_tales_tokens.dart';
import 'storybook_widgets.dart';

/// The shared page shell: warm paper background, an illustrated header, the
/// scrolling body, and (for hub screens) the bottom navigation.
class QTalesPage extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? art;
  final Widget? trailing;
  final Widget child;
  final Widget? bottomNavigationBar;
  final bool showBack;
  final bool centerTitle;
  final bool scroll;
  final EdgeInsetsGeometry padding;
  final Color background;
  final Color tint;

  const QTalesPage({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.art,
    this.trailing,
    this.bottomNavigationBar,
    this.showBack = true,
    this.centerTitle = false,
    this.scroll = true,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 20),
    this.background = QTalesColors.paper,
    this.tint = QTalesColors.paper,
  });

  @override
  Widget build(BuildContext context) {
    final body = Padding(padding: padding, child: child);
    return Scaffold(
      backgroundColor: background,
      bottomNavigationBar: bottomNavigationBar,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            QTalesHeader(
              title: title,
              subtitle: subtitle,
              art: art,
              trailing: trailing,
              showBack: showBack,
              centerTitle: centerTitle,
              tint: tint,
            ),
            Expanded(
              child: scroll
                  ? SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: body,
                    )
                  : body,
            ),
          ],
        ),
      ),
    );
  }
}

/// The compact white header: back arrow, illustrated badge, bold title.
class QTalesHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? art;
  final Widget? artWidget;
  final Widget? trailing;
  final bool showBack;
  final Color tint;
  final bool centerTitle;

  const QTalesHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.art,
    this.artWidget,
    this.trailing,
    this.showBack = true,
    this.tint = QTalesColors.paper,
    this.centerTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final canPop = showBack && Navigator.of(context).canPop();
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 10, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          bottom: BorderSide(color: QTalesColors.warmBorder, width: 1.2),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F123A5A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (showBack)
            Semantics(
              button: true,
              label: 'Back',
              child: PressableScale(
                onTap: canPop ? () => Navigator.maybePop(context) : null,
                pressedScale: 0.9,
                child: SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 19,
                    color: canPop
                        ? QTalesColors.inkStrong
                        : QTalesColors.inkMuted.withValues(alpha: 0.4),
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: 6),
          if (artWidget != null && !centerTitle) ...[
            artWidget!,
            const SizedBox(width: 9),
          ] else if (art != null && !centerTitle) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: QTalesColors.warmBorder, width: 1.1),
              ),
              padding: const EdgeInsets.all(4),
              child: ObjectArt(name: art!, size: 28),
            ),
            const SizedBox(width: 9),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: centerTitle
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  textAlign: centerTitle ? TextAlign.center : TextAlign.start,
                  overflow: TextOverflow.ellipsis,
                  style: QTalesType.title.copyWith(
                    fontSize: 18,
                    height: 1.15,
                    color: QTalesColors.inkStrong,
                  ),
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      subtitle!,
                      maxLines: 1,
                      textAlign: centerTitle
                          ? TextAlign.center
                          : TextAlign.start,
                      overflow: TextOverflow.ellipsis,
                      style: QTalesType.caption.copyWith(
                        color: QTalesColors.inkMuted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// The small numbered circle that marks every story and game.
class NumberBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color soft;
  final double size;
  final IconData? icon;

  const NumberBadge({
    super.key,
    required this.label,
    this.color = const Color(0xFF2F8F4E),
    this.soft = const Color(0xFFE4F6E7),
    this.size = 26,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: soft,
      shape: BoxShape.circle,
      border: Border.all(color: color, width: 1.6),
    ),
    child: icon != null
        ? Icon(icon, size: size * 0.55, color: color)
        : Text(
            label,
            style: QTalesType.label.copyWith(
              fontSize: size * 0.48,
              color: color,
            ),
          ),
  );
}

/// A large horizontal category card: illustration, bold title, chevron.
class CategoryCard extends StatelessWidget {
  final String title;
  final String art;
  final Color background;
  final Color border;
  final Color titleColor;
  final VoidCallback? onTap;
  final double height;
  final Widget? trailing;

  const CategoryCard({
    super.key,
    required this.title,
    required this.art,
    required this.background,
    required this.border,
    this.titleColor = QTalesColors.inkStrong,
    this.onTap,
    this.height = 74,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: title,
    child: PressableScale(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: border, width: 1.6),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14123456),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: height - 20,
              height: height - 20,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(2),
              child: ObjectArt(name: art, size: height - 24),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: QTalesType.title.copyWith(
                  fontSize: 17,
                  color: titleColor,
                ),
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right_rounded,
                  color: titleColor.withValues(alpha: 0.55),
                  size: 26,
                ),
          ],
        ),
      ),
    ),
  );
}

/// One compact story row: thumbnail, numbered circle, title, chevron.
///
/// Locked rows keep their artwork but are dimmed and non-tappable; completed
/// rows show a green tick in place of the number.
class StoryRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String scene;
  final int number;
  final bool locked;
  final bool done;
  final VoidCallback? onTap;
  final Color accent;
  final Color accentSoft;
  final double thumb;

  const StoryRow({
    super.key,
    required this.title,
    required this.scene,
    required this.number,
    this.subtitle,
    this.locked = false,
    this.done = false,
    this.onTap,
    this.accent = const Color(0xFF2F8F4E),
    this.accentSoft = const Color(0xFFE4F6E7),
    this.thumb = 54,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    enabled: !locked,
    label: '$title${locked ? ', locked' : ''}${done ? ', completed' : ''}',
    child: PressableScale(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: locked ? const Color(0xFFF6F4EF) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: locked ? const Color(0xFFE7E1D3) : QTalesColors.warmBorder,
            width: 1.3,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10123456),
              blurRadius: 7,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: thumb,
                height: thumb,
                child: locked
                    ? ColorFiltered(
                        colorFilter: const ColorFilter.matrix(<double>[
                          0.35, 0.35, 0.35, 0, 20, //
                          0.35, 0.35, 0.35, 0, 20, //
                          0.35, 0.35, 0.35, 0, 20, //
                          0, 0, 0, 1, 0, //
                        ]),
                        child: StorybookScene(
                          scene: scene,
                          height: thumb,
                          radius: 0,
                        ),
                      )
                    : StorybookScene(scene: scene, height: thumb, radius: 0),
              ),
            ),
            const SizedBox(width: 9),
            NumberBadge(
              label: '$number',
              color: done ? const Color(0xFF2F8F4E) : accent,
              soft: done ? const Color(0xFFE4F6E7) : accentSoft,
              icon: done ? Icons.check_rounded : null,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: QTalesType.titleSmall.copyWith(
                      fontSize: 15,
                      height: 1.2,
                      color: locked
                          ? QTalesColors.inkMuted
                          : QTalesColors.inkStrong,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: QTalesType.caption.copyWith(
                          color: QTalesColors.inkMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              locked ? Icons.lock_outline_rounded : Icons.chevron_right_rounded,
              size: locked ? 18 : 22,
              color: QTalesColors.inkMuted.withValues(alpha: locked ? 0.8 : 1),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A pastel library/game tile: illustration on a coloured plate, small title.
class IllustratedTile extends StatelessWidget {
  final String title;
  final String scene;
  final Widget? art;
  final String? badge;
  final Color background;
  final Color border;
  final VoidCallback? onTap;
  final double artHeight;
  final Widget? foot;
  final bool dim;

  const IllustratedTile({
    super.key,
    required this.title,
    this.scene = 'countryside',
    this.art,
    required this.background,
    required this.border,
    this.badge,
    this.onTap,
    this.artHeight = 74,
    this.foot,
    this.dim = false,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: title,
    child: PressableScale(
      onTap: onTap,
      pressedScale: 0.97,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 9),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12123456),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: dim
                      ? ColorFiltered(
                          colorFilter: const ColorFilter.matrix(<double>[
                            0.4, 0.4, 0.4, 0, 20, //
                            0.4, 0.4, 0.4, 0, 20, //
                            0.4, 0.4, 0.4, 0, 20, //
                            0, 0, 0, 1, 0, //
                          ]),
                          child:
                              art ??
                              StorybookScene(
                                scene: scene,
                                height: artHeight,
                                radius: 0,
                              ),
                        )
                      : art ??
                            StorybookScene(
                              scene: scene,
                              height: artHeight,
                              radius: 0,
                            ),
                ),
                if (badge != null)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: QTalesColors.warmBorder,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        badge!,
                        style: QTalesType.label.copyWith(
                          fontSize: 10,
                          color: QTalesColors.inkStrong,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: QTalesType.titleSmall.copyWith(
                fontSize: 13.5,
                height: 1.18,
                color: QTalesColors.inkStrong,
              ),
            ),
            if (foot != null) ...[const SizedBox(height: 3), foot!],
          ],
        ),
      ),
    ),
  );
}

/// The big golden action button from the reference.
///
/// It is a real [FilledButton] underneath so the platform semantics, focus
/// ring and disabled state stay intact; the storybook look comes from the
/// style: a warm gold fill, a darker gold edge and the brown ink label.
class SunnyButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double height;

  const SunnyButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return FilledButton.icon(
      onPressed: onPressed,
      icon: icon == null
          ? const SizedBox.shrink()
          : Icon(icon, size: 20),
      label: Text(
        label,
        maxLines: 2,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
      ),
      style: FilledButton.styleFrom(
        minimumSize: Size.fromHeight(height),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        backgroundColor: const Color(0xFFF7C948),
        foregroundColor: QTalesColors.sunnyInk,
        disabledBackgroundColor: const Color(0xFFE9E3D5),
        disabledForegroundColor: QTalesColors.inkMuted,
        elevation: enabled ? 2 : 0,
        shadowColor: const Color(0x33C08A00),
        side: BorderSide(
          color: enabled ? const Color(0xFFE0A800) : const Color(0xFFDCD4C4),
          width: 1.6,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: QTalesType.titleSmall.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// The green check button that answers an activity.
class CheckButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  const CheckButton({
    super.key,
    this.label = 'Check',
    this.onPressed,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return PressableScale(
      onTap: onPressed,
      pressedScale: 0.98,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFF3FA34D) : const Color(0xFFDCD8CC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: enabled ? const Color(0xFF2F8F4E) : const Color(0xFFCFC9BA),
            width: 1.6,
          ),
          boxShadow: enabled
              ? const [
                  BoxShadow(
                    color: Color(0x332F8F4E),
                    blurRadius: 9,
                    offset: Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: QTalesType.titleSmall.copyWith(
                  fontSize: 17,
                  color: enabled ? Colors.white : QTalesColors.inkMuted,
                ),
              ),
      ),
    );
  }
}

/// A word tile: a rounded, colourful chip that can be tapped or dragged.
class WordTileChip extends StatelessWidget {
  final String word;
  final bool used;
  final bool selected;
  final VoidCallback? onTap;
  final Color color;
  final Color border;

  const WordTileChip({
    super.key,
    required this.word,
    this.used = false,
    this.selected = false,
    this.onTap,
    this.color = const Color(0xFFFFF3C4),
    this.border = const Color(0xFFEBCB74),
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: word,
    child: PressableScale(
      onTap: onTap,
      pressedScale: 0.94,
      child: AnimatedOpacity(
        duration: QTalesMotion.quick,
        opacity: used ? 0.32 : 1,
        child: AnimatedContainer(
          duration: QTalesMotion.quick,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: selected ? QTalesColors.primary : border,
              width: selected ? 2 : 1.4,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14B08A2E),
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            word,
            style: QTalesType.titleSmall.copyWith(
              fontSize: 16,
              color: const Color(0xFF6B4A0C),
            ),
          ),
        ),
      ),
    ),
  );
}

/// An empty answer slot that fills as tiles are chosen.
class AnswerSlot extends StatelessWidget {
  final String? word;
  final VoidCallback? onTap;
  final int index;
  final bool correct;
  final bool wrong;

  const AnswerSlot({
    super.key,
    this.word,
    this.onTap,
    this.index = 0,
    this.correct = false,
    this.wrong = false,
  });

  @override
  Widget build(BuildContext context) {
    final filled = word != null && word!.isNotEmpty;
    final border = wrong
        ? QTalesColors.danger
        : correct
        ? const Color(0xFF2F8F4E)
        : filled
        ? QTalesColors.primary
        : const Color(0xFFD9D2C2);
    return Semantics(
      button: onTap != null,
      label: filled ? word : 'Answer slot ${index + 1}',
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.95,
        child: Container(
          constraints: const BoxConstraints(minWidth: 34, minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? const Color(0xFFFFF3C4) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: border,
              width: filled ? 1.8 : 1.4,
            ),
          ),
          child: Text(
            filled ? word! : '',
            style: QTalesType.titleSmall.copyWith(
              fontSize: 15.5,
              color: const Color(0xFF6B4A0C),
            ),
          ),
        ),
      ),
    );
  }
}

/// A thin warm divider used between compact rows.
class WarmDivider extends StatelessWidget {
  final double indent;
  const WarmDivider({super.key, this.indent = 0});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: indent),
    child: const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFF0E8D8),
    ),
  );
}

/// The illustrated countryside strip that closes the story lists.
class LandscapeFooter extends StatelessWidget {
  final double height;
  final String scene;
  const LandscapeFooter({
    super.key,
    this.height = 92,
    this.scene = 'countryside',
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: StorybookScene(scene: scene, height: height, radius: 16),
  );
}

/// A compact "current place" pill used in headers and hint bars.
class HintPill extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  final Color background;

  const HintPill({
    super.key,
    required this.text,
    this.icon = Icons.lightbulb_outline_rounded,
    this.color = const Color(0xFF8A5A20),
    this.background = const Color(0xFFFFF4D6),
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(11),
      border: Border.all(color: color.withValues(alpha: 0.25), width: 1.1),
    ),
    child: Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: QTalesType.caption.copyWith(
              color: color,
              fontSize: 11.5,
              height: 1.3,
            ),
          ),
        ),
      ],
    ),
  );
}
