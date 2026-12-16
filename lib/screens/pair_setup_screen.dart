import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/design/reference_widgets.dart';
import '../ui/design/storybook_widgets.dart';
import '../models/app_models.dart';
import '../state/learning_state.dart';
import '../ui/avatar_painter.dart';

/// Reading setup: choose Individual or Partner Mode, then name the readers.
///
/// Laid out in the reference grammar - pale cards, a green / blue mode pair,
/// rounded name fields and one golden action - so the step before the story
/// feels like part of the same illustrated app.
class PairSetupScreen extends StatefulWidget {
  final LearningState state;
  const PairSetupScreen({super.key, required this.state});

  @override
  State<PairSetupScreen> createState() => _PairSetupScreenState();
}

class _PairSetupScreenState extends State<PairSetupScreen> {
  late final TextEditingController _n1;
  late final TextEditingController _n2;
  String _g1 = 'boy';
  String _g2 = 'girl';
  late PlayMode _mode;

  bool get _isPartner => _mode == PlayMode.partner;

  @override
  void initState() {
    super.initState();
    _n1 = TextEditingController(text: widget.state.player1.name);
    _g1 = widget.state.player1.gender;
    _n2 = TextEditingController(text: widget.state.player2.name);
    _g2 = widget.state.player2.gender;
    _mode = widget.state.playMode;
  }

  @override
  void dispose() {
    _n1.dispose();
    _n2.dispose();
    super.dispose();
  }

  void _save() {
    widget.state.setPlayMode(_mode);
    final p1 = PlayerProfile(
      index: 1,
      name: _n1.text,
      gender: _g1,
      customised: false,
    );
    p1.avatar = (widget.state.player1.avatar.gender == _g1)
        ? widget.state.player1.avatar
        : Avatar(gender: _g1);
    widget.state.setPlayer(1, p1);

    // Individual Mode leaves any existing second-reader record untouched but
    // does not make the hidden reader part of the current setup.
    if (_isPartner) {
      final p2 = PlayerProfile(
        index: 2,
        name: _n2.text,
        gender: _g2,
        customised: false,
      );
      p2.avatar = (widget.state.player2.avatar.gender == _g2)
          ? widget.state.player2.avatar
          : Avatar(gender: _g2);
      widget.state.setPlayer(2, p2);
    }
  }

  void _customise() {
    if (_n1.text.trim().isEmpty || (_isPartner && _n2.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isPartner
                ? 'Type a name for both readers.'
                : 'Type a name for the reader.',
          ),
        ),
      );
      return;
    }
    _save();
    Navigator.pushNamed(context, '/avatar', arguments: {'index': 1});
  }

  void _continue() {
    if (_n1.text.trim().isEmpty || (_isPartner && _n2.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isPartner
                ? 'Type a name for both readers.'
                : 'Type a name for the reader.',
          ),
        ),
      );
      return;
    }
    _save();
    Navigator.pushNamed(context, '/avatar', arguments: {'index': 1});
  }

  @override
  Widget build(BuildContext context) => QTalesPage(
    title: 'Reading Setup',
    subtitle: 'Individual or partner, then the reader names',
    art: 'heart',
    padding: EdgeInsets.zero,
    scroll: false,
    bottomNavigationBar: _bottomBar(),
    child: SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose Mode',
            style: QTalesType.label.copyWith(
              fontSize: 13,
              color: QTalesColors.ink,
            ),
          ),
          const SizedBox(height: 7),
          CategoryCard(
            title: 'Individual',
            art: 'star',
            height: 62,
            background: const Color(0xFFE8F8EC),
            border: const Color(0xFFB8E3C2),
            titleColor: const Color(0xFF1F6B38),
            trailing: _ModeTick(selected: !_isPartner),
            onTap: () => setState(() => _mode = PlayMode.individual),
          ),
          const SizedBox(height: 7),
          CategoryCard(
            title: 'Partner',
            art: 'heart',
            height: 62,
            background: const Color(0xFFE8F2FC),
            border: const Color(0xFFBBD6EE),
            titleColor: const Color(0xFF1D4F7A),
            trailing: _ModeTick(selected: _isPartner),
            onTap: () => setState(() => _mode = PlayMode.partner),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                _isPartner ? 'Two readers share one adventure' : 'Who is reading?',
                style: QTalesType.titleSmall.copyWith(
                  fontSize: 14.5,
                  color: QTalesColors.inkStrong,
                ),
              ),
              const Spacer(),
              Text(
                _isPartner ? 'Reader 1 & 2' : 'Reader 1',
                style: QTalesType.caption.copyWith(
                  fontSize: 11,
                  color: QTalesColors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _readerCard(1, _n1, (v) => _g1 = v, _g1),
          if (_isPartner) ...[
            const SizedBox(height: 8),
            _readerCard(2, _n2, (v) => _g2 = v, _g2),
          ],
        ],
      ),
    ),
  );

  Widget _bottomBar() => Container(
    color: Colors.white,
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton.icon(
              onPressed: _customise,
              icon: const Icon(Icons.face_rounded, size: 18),
              label: Text(
                _isPartner ? 'Customize Avatars' : 'Customize Avatar',
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: SunnyButton(
                label: 'Next',
                icon: Icons.arrow_forward_rounded,
                onPressed: _continue,
                height: 50,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _readerCard(
    int idx,
    TextEditingController c,
    void Function(String) onGender,
    String gender,
  ) {
    final avatar = widget.state.player(idx).avatar;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: QTalesColors.warmBorder, width: 1.3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10123456),
            blurRadius: 7,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF6E6),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE2D6BE), width: 1.6),
            ),
            child: ClipOval(child: AvatarView(avatar: avatar, size: 56)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reader $idx',
                  style: QTalesType.label.copyWith(
                    fontSize: 12,
                    color: QTalesColors.inkMuted,
                  ),
                ),
                const SizedBox(height: 3),
                TextField(
                  controller: c,
                  textCapitalization: TextCapitalization.words,
                  style: QTalesType.body.copyWith(
                    color: QTalesColors.inkStrong,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Type your name...',
                    filled: true,
                    fillColor: const Color(0xFFFFFDF8),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 11,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(
                        color: QTalesColors.warmBorder,
                        width: 1.2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(
                        color: QTalesColors.warmBorder,
                        width: 1.2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(
                        color: QTalesColors.primary,
                        width: 1.7,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (final option in const [
                      ('boy', 'Boy'),
                      ('girl', 'Girl'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _GenderChoice(
                          label: option.$2,
                          selected: gender == option.$1,
                          onTap: () => setState(() => onGender(option.$1)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTick extends StatelessWidget {
  final bool selected;
  const _ModeTick({required this.selected});

  @override
  Widget build(BuildContext context) => Icon(
    selected
        ? Icons.check_circle_rounded
        : Icons.radio_button_unchecked_rounded,
    size: 22,
    color: selected ? QTalesColors.leafGreen : QTalesColors.inkMuted,
  );
}

class _GenderChoice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _GenderChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: ExcludeSemantics(
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.94,
        child: AnimatedContainer(
          duration: QTalesMotion.quick,
          curve: QTalesMotion.enter,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? QTalesColors.sunnySoft : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? const Color(0xFFE0A800)
                  : QTalesColors.warmBorder,
              width: selected ? 1.8 : 1.2,
            ),
          ),
          child: Text(
            label,
            style: QTalesType.label.copyWith(
              fontSize: 12,
              color: selected
                  ? QTalesColors.sunnyInk
                  : QTalesColors.inkMuted,
            ),
          ),
        ),
      ),
    ),
  );
}
