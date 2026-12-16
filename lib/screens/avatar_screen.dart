import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../state/learning_state.dart';
import '../ui/avatar_catalog.dart';
import '../ui/avatar_painter.dart';
import '../ui/design/q_tales_tokens.dart';
import '../ui/design/reference_widgets.dart';
import '../ui/design/storybook_widgets.dart';

/// Choose-your-avatar setup, laid out like the reference: a grid of friendly
/// circular faces, the reader's name, the reading mode, then the detailed
/// look editor.
///
/// Selections are kept locally until the reader continues, then written to the
/// player and to the linked learner record (the same flow the app has always
/// used). All ids stay unchanged, so existing saves keep working.
class AvatarScreen extends StatefulWidget {
  final LearningState state;
  const AvatarScreen({super.key, required this.state});

  @override
  State<AvatarScreen> createState() => _AvatarScreenState();
}

class _AvatarScreenState extends State<AvatarScreen> {
  int index = 1;
  late String gender;
  late String skin;
  late String hairStyle;
  late String hairColor;
  late String outfit;
  late String accessory;
  late PlayMode _mode;
  late final TextEditingController _name;
  bool _loaded = false;
  final math.Random _random = math.Random();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args['index'] is int) {
      index = args['index'] as int;
    }
    final p = widget.state.player(index);
    gender = p.gender;
    skin = AvatarCatalog.safeSkin(p.avatar.skin);
    hairStyle = AvatarCatalog.safeHairStyle(p.avatar.hairStyle);
    hairColor = AvatarCatalog.safeHairColor(p.avatar.hairColor);
    outfit = AvatarCatalog.safeOutfit(p.avatar.outfit);
    accessory = AvatarCatalog.safeAccessory(p.avatar.accessory);
    _mode = widget.state.playMode;
    _name = TextEditingController(text: p.name);
  }

  @override
  void dispose() {
    if (_loaded) _name.dispose();
    super.dispose();
  }

  Avatar get _avatar => Avatar(
    gender: gender,
    skin: skin,
    hairStyle: hairStyle,
    hairColor: hairColor,
    outfit: outfit,
    accessory: accessory,
  );

  String get _summary {
    final tone = AvatarCatalog.labelOf(AvatarCatalog.skins, skin);
    final hair = AvatarCatalog.labelOf(AvatarCatalog.hairStyles, hairStyle);
    final fit = AvatarCatalog.labelOf(AvatarCatalog.outfits, outfit);
    return '$tone • $hair hair • $fit';
  }

  /// Eight ready-made faces. They are combinations of the same catalog ids the
  /// detailed editor uses, so choosing one is exactly the same as picking each
  /// option by hand.
  List<Avatar> get _presets {
    final skins = AvatarCatalog.skins;
    final hairs = AvatarCatalog.hairStyles;
    final colors = AvatarCatalog.hairColorOptions;
    final outfits = AvatarCatalog.outfits;
    return List.generate(8, (i) {
      return Avatar(
        gender: gender,
        skin: skins[(i * 3) % skins.length].id,
        hairStyle: hairs[i % hairs.length].id,
        hairColor: colors[(i + 2) % colors.length].id,
        outfit: outfits[(i * 2 + 1) % outfits.length].id,
        accessory: AvatarCatalog.defaultAccessory,
      );
    });
  }

  bool _isPreset(Avatar a) =>
      a.skin == skin && a.hairStyle == hairStyle && a.outfit == outfit;

  void _applyPreset(Avatar a) => setState(() {
    skin = a.skin;
    hairStyle = a.hairStyle;
    hairColor = a.hairColor;
    outfit = a.outfit;
  });

  void _save() {
    final p = widget.state.player(index);
    final typed = _name.text.trim();
    if (typed.isNotEmpty) p.name = typed;
    p.gender = gender;
    p.avatar = _avatar;
    p.customised = true;
    widget.state.setPlayMode(_mode);
    widget.state.setPlayer(index, p);
    widget.state.setStudentAvatar(
      widget.state.slotStudent['$index'] ?? '',
      _avatar,
    ); // no-op if not linked yet
  }

  void _continue() {
    _save();
    if (index == 1 && widget.state.playMode == PlayMode.partner) {
      Navigator.pushReplacementNamed(
        context,
        '/avatar',
        arguments: {'index': 2},
      );
    } else {
      widget.state.confirmPair();
      Navigator.pushNamedAndRemoveUntil(context, '/stories', (_) => false);
    }
  }

  void _surprise() {
    setState(() {
      skin =
          AvatarCatalog.skins[_random.nextInt(AvatarCatalog.skins.length)].id;
      hairStyle = AvatarCatalog
          .hairStyles[_random.nextInt(AvatarCatalog.hairStyles.length)]
          .id;
      hairColor = AvatarCatalog
          .hairColorOptions[_random.nextInt(
            AvatarCatalog.hairColorOptions.length,
          )]
          .id;
      outfit = AvatarCatalog
          .outfits[_random.nextInt(AvatarCatalog.outfits.length)]
          .id;
      accessory = AvatarCatalog
          .accessories[_random.nextInt(AvatarCatalog.accessories.length)]
          .id;
    });
  }

  @override
  Widget build(BuildContext context) {
    return QTalesPage(
      title: 'Choose Your Avatar',
      centerTitle: true,
      art: 'heart',
      scroll: false,
      padding: EdgeInsets.zero,
      bottomNavigationBar: _bottomBar(context),
      trailing: Semantics(
        button: true,
        label: 'Surprise me',
        child: PressableScale(
          onTap: _surprise,
          pressedScale: 0.9,
          child: const SizedBox(
            width: 38,
            height: 38,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 20,
              color: QTalesColors.primary,
            ),
          ),
        ),
      ),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _presetGrid(),
            const SizedBox(height: 4),
            Center(
              child: Text(
                _summary,
                textAlign: TextAlign.center,
                style: QTalesType.caption.copyWith(
                  color: QTalesColors.inkMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 14),
            _label('Enter Your Name'),
            const SizedBox(height: 6),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              style: QTalesType.body.copyWith(color: QTalesColors.inkStrong),
              decoration: InputDecoration(
                hintText: 'Type your name...',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(
                  Icons.person_outline_rounded,
                  size: 20,
                  color: QTalesColors.inkMuted,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: QTalesColors.warmBorder,
                    width: 1.3,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: QTalesColors.warmBorder,
                    width: 1.3,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: QTalesColors.primary,
                    width: 1.8,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _label('Choose Mode'),
            const SizedBox(height: 6),
            _modeRow(
              mode: PlayMode.individual,
              icon: Icons.person_rounded,
              title: 'Individual',
              subtitle: 'Play on your own.',
              color: const Color(0xFF2F8F4E),
              soft: const Color(0xFFE8F8EC),
            ),
            const SizedBox(height: 6),
            _modeRow(
              mode: PlayMode.partner,
              icon: Icons.people_alt_rounded,
              title: 'Partner',
              subtitle: 'Play with a friend.',
              color: const Color(0xFF2C6FA8),
              soft: const Color(0xFFE8F2FC),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.palette_outlined,
                  size: 17,
                  color: QTalesColors.inkMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  'Make it yours',
                  style: QTalesType.titleSmall.copyWith(
                    color: QTalesColors.inkStrong,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pick a look - it saves when you continue.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: QTalesType.caption.copyWith(
                      fontSize: 11,
                      color: QTalesColors.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _section(
              title: 'Skin tone',
              options: AvatarCatalog.skins,
              selected: skin,
              onSelect: (v) => setState(() => skin = v),
              preview: (o) => _swatch(AvatarCatalog.skinColors[o.id]!),
            ),
            _section(
              title: 'Hair style',
              options: AvatarCatalog.hairStyles,
              selected: hairStyle,
              onSelect: (v) => setState(() => hairStyle = v),
              preview: (o) => _mini(_avatar.copyWith(hairStyle: o.id)),
            ),
            _section(
              title: 'Hair color',
              options: AvatarCatalog.hairColorOptions,
              selected: hairColor,
              onSelect: (v) => setState(() => hairColor = v),
              preview: (o) => _swatch(AvatarCatalog.hairColors[o.id]!),
            ),
            _section(
              title: 'Outfit',
              options: AvatarCatalog.outfits,
              selected: outfit,
              onSelect: (v) => setState(() => outfit = v),
              preview: (o) => _mini(_avatar.copyWith(outfit: o.id)),
            ),
            _section(
              title: 'Accessory',
              options: AvatarCatalog.accessories,
              selected: accessory,
              onSelect: (v) => setState(() => accessory = v),
              preview: (o) => _mini(_avatar.copyWith(accessory: o.id)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
    text,
    style: QTalesType.label.copyWith(
      fontSize: 13,
      color: QTalesColors.ink,
      letterSpacing: 0.2,
    ),
  );

  Widget _presetGrid() {
    final presets = _presets;
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final columns = constraints.maxWidth >= 420 ? 5 : 4;
        final size =
            ((constraints.maxWidth - gap * (columns - 1)) / columns)
                .clamp(48.0, 72.0);
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < presets.length; i++)
              _PresetFace(
                avatar: presets[i],
                size: size,
                selected: _isPreset(presets[i]),
                onTap: () => _applyPreset(presets[i]),
              ),
          ],
        );
      },
    );
  }

  Widget _modeRow({
    required PlayMode mode,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color soft,
  }) {
    final selected = _mode == mode;
    return Semantics(
      button: true,
      selected: selected,
      label: '$title mode',
      child: ExcludeSemantics(
        child: PressableScale(
          onTap: () {
            setState(() => _mode = mode);
            widget.state.setPlayMode(mode);
          },
          pressedScale: 0.98,
          child: AnimatedContainer(
            duration: QTalesMotion.quick,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? soft : Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: selected ? color : QTalesColors.warmBorder,
                width: selected ? 1.9 : 1.3,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: selected ? color : color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 17,
                    color: selected ? Colors.white : color,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: QTalesType.titleSmall.copyWith(
                          fontSize: 14.5,
                          color: QTalesColors.inkStrong,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: QTalesType.caption.copyWith(
                          fontSize: 11,
                          color: QTalesColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 19,
                  color: selected ? color : QTalesColors.inkMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _section({
    required String title,
    required List<AvatarOption> options,
    required String selected,
    required ValueChanged<String> onSelect,
    required Widget Function(AvatarOption) preview,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: QTalesType.label.copyWith(
              fontSize: 12.5,
              color: QTalesColors.ink,
            ),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final option in options)
                _OptionTile(
                  section: title,
                  option: option,
                  selected: option.id == selected,
                  preview: preview(option),
                  onTap: () => onSelect(option.id),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mini(Avatar avatar) => AvatarView(avatar: avatar, size: 52);

  Widget _swatch(Color color) {
    final light = Color.lerp(color, Colors.white, 0.28)!;
    final shade = Color.lerp(color, Colors.black, 0.16)!;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light, color, shade],
        ),
        border: Border.all(color: Colors.white, width: 2.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(BuildContext context) {
    final nextReader = index == 1 && _mode == PlayMode.partner;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SunnyButton(
            label: nextReader ? 'Next Reader' : 'Finish Setup',
            icon: nextReader
                ? Icons.arrow_forward_rounded
                : Icons.check_rounded,
            onPressed: _continue,
            height: 50,
          ),
        ),
      ),
    );
  }
}

/// One circular face in the choose-your-avatar grid.
class _PresetFace extends StatelessWidget {
  final Avatar avatar;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  const _PresetFace({
    required this.avatar,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Avatar option',
      child: ExcludeSemantics(
        child: PressableScale(
          onTap: onTap,
          pressedScale: 0.92,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: QTalesMotion.quick,
                width: size,
                height: size,
                padding: EdgeInsets.all(selected ? 3 : 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? QTalesColors.mintSoft
                      : const Color(0xFFFFF6E6),
                  border: Border.all(
                    color: selected
                        ? const Color(0xFF2F8F4E)
                        : const Color(0xFFE2D6BE),
                    width: selected ? 2.6 : 1.6,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14123456),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: AvatarView(avatar: avatar, size: size),
                ),
              ),
              if (selected)
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 19,
                    height: 19,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2F8F4E),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.6),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String section;
  final AvatarOption option;
  final bool selected;
  final Widget preview;
  final VoidCallback onTap;

  const _OptionTile({
    required this.section,
    required this.option,
    required this.selected,
    required this.preview,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$section: ${option.label}',
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 72,
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
            decoration: BoxDecoration(
              color: selected
                  ? QTalesColors.sunnySoft
                  : Colors.white.withValues(alpha: 0.86),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? const Color(0xFFE0A800)
                    : QTalesColors.warmBorder,
                width: selected ? 2 : 1.1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 54, child: Center(child: preview)),
                const SizedBox(height: 3),
                Text(
                  option.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: QTalesType.caption.copyWith(
                    height: 1.12,
                    fontSize: 10.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? QTalesColors.sunnyInk
                        : QTalesColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
