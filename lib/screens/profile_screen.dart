import 'package:flutter/material.dart';

import '../ui/design/q_tales_labels.dart';
import '../ui/art/storybook_scenes.dart';
import '../ui/design/reference_widgets.dart';
import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';
import '../models/app_models.dart';
import '../state/learning_state.dart';
import '../ui/avatar_painter.dart';
import '../ui/hub_nav.dart';

/// The profile: who is reading, which learner is active, and the way into
/// the settings.
class ProfileScreen extends StatefulWidget {
  final LearningState state;
  const ProfileScreen({super.key, required this.state});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  /// Held for the screen's lifetime: the rename dialog animates out after it
  /// closes, so disposing the controller immediately would break that frame.
  final TextEditingController _renameController = TextEditingController();

  @override
  void dispose() {
    _renameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final me = state.player1;
    final name = me.name.trim().isEmpty ? 'Reader 1' : me.name.trim();
    final partner = state.playMode == PlayMode.partner;

    return QTalesPage(
      title: 'Profile',
      centerTitle: true,
      art: 'heart',
      bottomNavigationBar: const HubNav(selected: 3),
      trailing: Semantics(
        button: true,
        label: 'Settings',
        child: PressableScale(
          onTap: () => Navigator.pushNamed(context, '/settings'),
          pressedScale: 0.9,
          child: const SizedBox(
            width: 38,
            height: 38,
            child: Icon(
              Icons.settings_rounded,
              size: 21,
              color: QTalesColors.inkStrong,
            ),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _hero(context, me, name),
          const SizedBox(height: 10),
          _infoStrip(context, state),
          if (partner) ...[
            const SizedBox(height: 10),
            _secondReader(context, state),
          ],
          const SizedBox(height: 10),
          _stats(state),
          if (state.visibleStudents.length > 1) ...[
            const SizedBox(height: 12),
            Text(
              'Active learner',
              style: QTalesType.label.copyWith(
                fontSize: 12,
                color: QTalesColors.inkMuted,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: state.visibleStudents
                  .map(
                    (s) => PressableScale(
                      onTap: () => state.setActiveStudent(s.id),
                      pressedScale: 0.96,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: state.activeStudentId == s.id
                              ? QTalesColors.sunnySoft
                              : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: state.activeStudentId == s.id
                                ? const Color(0xFFE0A800)
                                : QTalesColors.warmBorder,
                            width: 1.3,
                          ),
                        ),
                        child: Text(
                          s.name,
                          style: QTalesType.label.copyWith(
                            fontSize: 12,
                            color: state.activeStudentId == s.id
                                ? QTalesColors.sunnyInk
                                : QTalesColors.inkMuted,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'My account',
            style: QTalesType.label.copyWith(
              fontSize: 12,
              color: QTalesColors.inkMuted,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: QTalesColors.warmBorder, width: 1.3),
            ),
            child: Column(
              children: [
                _option(
                  art: 'heart',
                  background: QTalesColors.roseSoft,
                  title: 'Change Avatar',
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/avatar',
                    arguments: {'index': me.index},
                  ),
                ),
                const WarmDivider(indent: 54),
                _option(
                  art: 'pencil',
                  background: QTalesColors.butterSoft,
                  title: 'Edit Name',
                  onTap: () => _rename(context, me.index),
                ),
                const WarmDivider(indent: 54),
                _option(
                  art: 'star',
                  background: QTalesColors.mintSoft,
                  title: 'Change Mode',
                  value: partner ? 'Partner' : 'Individual',
                  onTap: () => Navigator.pushNamed(context, '/pair'),
                ),
                const WarmDivider(indent: 54),
                _option(
                  art: 'magnifier',
                  background: QTalesColors.skyBlueSoft,
                  title: 'My Progress',
                  onTap: () => Navigator.pushNamed(context, '/progress'),
                ),
                const WarmDivider(indent: 54),
                _option(
                  art: 'books',
                  background: QTalesColors.lilacSoft,
                  title: 'Help and Guide',
                  onTap: () => Navigator.pushNamed(context, '/how'),
                ),
                const WarmDivider(indent: 54),
                _option(
                  art: 'gear',
                  background: QTalesColors.skyBlueSoft,
                  title: 'Settings',
                  onTap: () => Navigator.pushNamed(context, '/settings'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              'Happy Reading!',
              style: QTalesType.titleSmall.copyWith(
                fontSize: 13,
                color: QTalesColors.inkMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context, PlayerProfile me, String name) => Container(
    padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: QTalesColors.warmBorder, width: 1.4),
      boxShadow: QTalesShadow.card,
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF6E6),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE0A800), width: 2),
          ),
          child: ClipOval(child: AvatarView(avatar: me.avatar, size: 68)),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: QTalesType.headline.copyWith(
                        fontSize: 21,
                        color: QTalesColors.inkStrong,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Semantics(
                    button: true,
                    label: 'Rename reader ${me.index}',
                    child: PressableScale(
                      onTap: () => _rename(context, me.index),
                      pressedScale: 0.9,
                      child: const Padding(
                        padding: EdgeInsets.all(2),
                        child: Icon(
                          Icons.edit_rounded,
                          size: 16,
                          color: QTalesColors.inkMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                '${QTalesLabels.gender(me.gender)} \u2022 Reader ${me.index}',
                style: QTalesType.caption.copyWith(
                  color: QTalesColors.inkMuted,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'Change the look',
          child: PressableScale(
            onTap: () => Navigator.pushNamed(
              context,
              '/avatar',
              arguments: {'index': me.index},
            ),
            pressedScale: 0.9,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: QTalesColors.skyBlueSoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFBBD6EE),
                  width: 1.2,
                ),
              ),
              child: const Icon(
                Icons.face_rounded,
                size: 19,
                color: Color(0xFF2C6FA8),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _infoStrip(BuildContext context, LearningState state) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xFFFFFBF0),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: QTalesColors.warmBorder, width: 1.2),
    ),
    child: Row(
      children: [
        Expanded(
          child: _infoCell(
            'Mode',
            state.playMode == PlayMode.partner ? 'Partner' : 'Individual',
            const Color(0xFF2C6FA8),
          ),
        ),
        Container(width: 1, height: 28, color: QTalesColors.warmBorder),
        Expanded(
          child: _infoCell('Grade', 'Grade 4', const Color(0xFF2F8F4E)),
        ),
        Container(width: 1, height: 28, color: QTalesColors.warmBorder),
        Expanded(
          child: _infoCell(
            'Stories',
            '${state.completedStories.where((id) => id <= 8).length}/8',
            const Color(0xFF8A5A20),
          ),
        ),
      ],
    ),
  );

  Widget _infoCell(String label, String value, Color color) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: QTalesType.caption.copyWith(
          fontSize: 9.5,
          letterSpacing: 0.4,
          color: QTalesColors.inkMuted,
        ),
      ),
      Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: QTalesType.titleSmall.copyWith(fontSize: 13, color: color),
      ),
    ],
  );

  Widget _secondReader(BuildContext context, LearningState state) {
    final p = state.player2;
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 8, 8, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: QTalesColors.warmBorder, width: 1.3),
      ),
      child: Row(
        children: [
          ClipOval(
            child: AvatarView(avatar: p.avatar, size: 42),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              p.name.trim().isEmpty ? 'Reader 2' : p.name.trim(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: QTalesType.titleSmall.copyWith(
                fontSize: 14,
                color: QTalesColors.inkStrong,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded, size: 18),
            tooltip: 'Rename reader 2',
            onPressed: () => _rename(context, 2),
          ),
          IconButton(
            icon: const Icon(Icons.face_rounded, size: 18),
            tooltip: 'Change the look',
            onPressed: () => Navigator.pushNamed(
              context,
              '/avatar',
              arguments: {'index': 2},
            ),
          ),
        ],
      ),
    );
  }

  Widget _stats(LearningState state) => Container(
    padding: const EdgeInsets.symmetric(vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: QTalesColors.warmBorder, width: 1.3),
    ),
    child: Row(
      children: [
        _ProfileStat(
          icon: Icons.auto_stories_rounded,
          value: '${state.completedStories.where((id) => id <= 8).length}/8',
          label: 'stories',
          accent: QTalesColors.primary,
        ),
        const _StatDivider(),
        _ProfileStat(
          icon: Icons.star_rounded,
          value: '${state.stars}',
          label: 'stars',
          accent: QTalesColors.goldDeep,
        ),
        const _StatDivider(),
        _ProfileStat(
          icon: Icons.monetization_on_rounded,
          value: '${state.coins}',
          label: 'coins',
          accent: QTalesColors.success,
        ),
      ],
    ),
  );

  Widget _option({
    required String art,
    required Color background,
    required String title,
    String? value,
    required VoidCallback onTap,
  }) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        child: Row(
          children: [
            ArtTile(art: art, size: 36, background: background),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: QTalesType.titleSmall.copyWith(
                  fontSize: 14,
                  color: QTalesColors.inkStrong,
                ),
              ),
            ),
            if (value != null)
              Text(
                value,
                style: QTalesType.caption.copyWith(
                  fontSize: 11,
                  color: QTalesColors.inkMuted,
                ),
              ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: QTalesColors.inkMuted,
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _rename(BuildContext context, int index) async {
    final state = widget.state;
    final controller = _renameController;
    controller.text = state.player(index).name;
    final name = await showStorybookDialog<String>(
      context: context,
      icon: Icons.edit_rounded,
      title: 'Rename reader $index',
      builder: (ctx) => TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(hintText: 'Type a name'),
      ),
      actions: [
        Builder(
          builder: (ctx) => OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ),
        Builder(
          builder: (ctx) => FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ),
      ],
    );
    if (name == null || name.trim().isEmpty) return;
    final p = state.player(index);
    p.name = name.trim();
    state.setPlayer(index, p);
    final sid = state.slotStudent['$index'];
    if (sid != null && sid.isNotEmpty) state.renameStudent(sid, name.trim());
  }
}

/// One of the three quiet totals under the reader cards.
class _ProfileStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color accent;

  const _ProfileStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 22, color: accent),
        const SizedBox(height: 2),
        Text(
          value,
          style: QTalesType.title.copyWith(
            fontSize: 20,
            color: QTalesColors.inkStrong,
          ),
        ),
        Text(
          label,
          style: QTalesType.caption.copyWith(color: QTalesColors.inkMuted),
        ),
      ],
    ),
  );
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 38,
    color: QTalesColors.border,
  );
}
