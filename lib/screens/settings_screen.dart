import 'package:flutter/material.dart';

import '../ui/art/storybook_scenes.dart';
import '../ui/design/reference_widgets.dart';
import '../ui/hub_nav.dart';
import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';
import '../services/godot_import.dart';
import '../services/sound_service.dart';
import '../services/word_audio_service.dart';
import '../state/learning_state.dart';

/// Settings for the grown-ups: sound, text size, data and diagnostics.
class SettingsScreen extends StatefulWidget {
  final LearningState state;
  const SettingsScreen({super.key, required this.state});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<String> _quarantined = const [];

  /// What the last "Try the sound" tap managed to do.
  String _soundNote = 'Tap to hear a chime and a spoken word.';

  /// Kept alive for the lifetime of the screen: the import dialog animates
  /// out after it closes, so disposing the controller immediately would break
  /// the closing frame.
  final TextEditingController _importController = TextEditingController();

  @override
  void dispose() {
    _importController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadQuarantine();
  }

  /// Plays one effect and one spoken word, so a teacher can tell at once
  /// whether the device's audio is working.
  Future<void> _trySound() async {
    await SoundService.correct();
    final spoke = await WordAudioService.instance.speak('river');
    if (!mounted) return;
    setState(() {
      _soundNote = spoke
          ? 'That was a chime and the word "river".'
          : 'The chime played. This device has no English voice installed, '
                'so the spoken word could not play.';
    });
  }

  Future<void> _loadQuarantine() async {
    final files = await widget.state.quarantinedFiles();
    if (mounted) setState(() => _quarantined = files);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return QTalesPage(
      title: 'Settings',
      subtitle: 'For grown-ups',
      art: 'gear',
      tint: QTalesColors.skyBlueSoft,
      bottomNavigationBar: const HubNav(selected: -1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.saveProblem != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7DC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFEFD79A),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: Color(0xFF8A5A20),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        state.saveProblem!,
                        style: QTalesType.caption.copyWith(
                          fontSize: 11,
                          color: QTalesColors.inkSoft,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      visualDensity: VisualDensity.compact,
                      onPressed: state.dismissSaveProblem,
                    ),
                  ],
                ),
              ),
            ),
          _label('Sound and audio'),
          _group([
            _switchRow(
              art: 'star',
              background: QTalesColors.butterSoft,
              title: 'Music',
              value: state.musicOn,
              onChanged: state.setMusic,
            ),
            _switchRow(
              art: 'bell',
              background: QTalesColors.mintSoft,
              title: 'Sound effects',
              value: state.sfxOn,
              onChanged: state.setSfx,
            ),
            _actionRow(
              art: 'bell',
              background: QTalesColors.tealSoft,
              title: 'Try the sound',
              hint: _soundNote,
              onTap: _trySound,
            ),
          ]),
          _label('Font size'),
          _group([
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 8, 9, 4),
              child: SegmentedButton<double>(
                segments: const [
                  ButtonSegment(value: 0.9, label: Text('Small')),
                  ButtonSegment(value: 1.0, label: Text('Normal')),
                  ButtonSegment(value: 1.15, label: Text('Large')),
                  ButtonSegment(value: 1.3, label: Text('XL')),
                ],
                selected: {state.textScale},
                onSelectionChanged: (sel) => state.setTextScale(sel.first),
                showSelectedIcon: false,
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return QTalesColors.sunnySoft;
                    }
                    return Colors.white;
                  }),
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return QTalesColors.sunnyInk;
                    }
                    return QTalesColors.inkMuted;
                  }),
                  side: WidgetStateProperty.all(
                    const BorderSide(
                      color: QTalesColors.warmBorder,
                      width: 1.2,
                    ),
                  ),
                  textStyle: WidgetStateProperty.all(
                    QTalesType.label.copyWith(fontSize: 11.5),
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(9, 0, 9, 9),
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBF0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: QTalesColors.warmBorder, width: 1.1),
              ),
              child: Text(
                'The river whispered under the old bridge.',
                style: QTalesType.body.copyWith(
                  fontSize: 15,
                  color: QTalesColors.inkStrong,
                ),
              ),
            ),
          ]),
          _label('Your data'),
          _group([
            _actionRow(
              art: 'pencil',
              background: QTalesColors.skyBlueSoft,
              title: 'Import from Q-Tales (Godot)',
              hint: 'Paste an exported save file.',
              onTap: _importGodot,
            ),
            if (_quarantined.isNotEmpty)
              _actionRow(
                art: 'star',
                background: QTalesColors.butterSoft,
                title: '${_quarantined.length} recovered file(s) kept',
                hint: _quarantined.last.split(RegExp(r'[/\\]')).last,
              ),
          ]),
          _label('About and help'),
          _group([
            _actionRow(
              art: 'books',
              background: QTalesColors.lilacSoft,
              title: 'Help and Guide',
              hint: 'How reading, tasks and rewards work',
              onTap: () => Navigator.pushNamed(context, '/how'),
            ),
            _actionRow(
              art: 'magnifier',
              background: QTalesColors.skyBlueSoft,
              title: 'Diagnostics',
              hint: 'Startup, frame timing and transitions',
              onTap: () => Navigator.pushNamed(context, '/diagnostics'),
            ),
            _actionRow(
              art: 'books',
              background: QTalesColors.peachSoft,
              title: 'About Q-Tales',
              hint: 'Licences for the bundled fonts and artwork',
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Q-Tales',
                applicationVersion: '1.0.0',
              ),
            ),
            _actionRow(
              art: 'bin',
              background: QTalesColors.roseSoft,
              title: 'Reset all progress',
              hint: 'Clears pair, rewards and learner records',
              danger: true,
              onTap: _confirmReset,
            ),
          ]),
          const SizedBox(height: 14),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const ObjectArt(name: 'heart', size: 20),
                const SizedBox(width: 6),
                Text(
                  'Happy Reading!',
                  style: QTalesType.titleSmall.copyWith(
                    fontSize: 14,
                    color: QTalesColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6, top: 2),
    child: Text(
      text,
      style: QTalesType.label.copyWith(
        fontSize: 12,
        color: QTalesColors.inkMuted,
      ),
    ),
  );

  Widget _group(List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: QTalesColors.warmBorder, width: 1.3),
    ),
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const WarmDivider(indent: 52),
          children[i],
        ],
      ],
    ),
  );

  Widget _switchRow({
    required String art,
    required Color background,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => SwitchListTile(
    dense: true,
    visualDensity: VisualDensity.compact,
    contentPadding: const EdgeInsets.fromLTRB(9, 0, 6, 0),
    secondary: ArtTile(art: art, size: 34, background: background),
    title: Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: QTalesType.titleSmall.copyWith(
        fontSize: 14,
        color: QTalesColors.inkStrong,
      ),
    ),
    activeThumbColor: Colors.white,
    activeTrackColor: const Color(0xFF3FA34D),
    inactiveThumbColor: Colors.white,
    inactiveTrackColor: const Color(0xFFE3DCCB),
    value: value,
    onChanged: onChanged,
  );

  Widget _actionRow({
    required String art,
    required Color background,
    required String title,
    String? hint,
    VoidCallback? onTap,
    bool danger = false,
  }) => Semantics(
    button: onTap != null,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        child: Row(
          children: [
            ArtTile(art: art, size: 34, background: background),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: QTalesType.titleSmall.copyWith(
                      fontSize: 14,
                      color: danger
                          ? QTalesColors.danger
                          : QTalesColors.inkStrong,
                    ),
                  ),
                  if (hint != null)
                    Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: QTalesType.caption.copyWith(
                        fontSize: 10.5,
                        color: QTalesColors.inkMuted,
                      ),
                    ),
                ],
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

  Future<void> _importGodot() async {
    final controller = _importController;
    controller.clear();
    final raw = await showStorybookDialog<String>(
      context: context,
      icon: Icons.file_upload_outlined,
      title: 'Import a Godot save',
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Paste the contents of readquest_save.json here. Nothing is '
            'written until you confirm, and AppDev_v2 is never touched.',
            style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkSoft),
          ),
          const SizedBox(height: QTalesSpace.md),
          TextField(
            controller: controller,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: '{ "version": 3, ... }',
            ),
          ),
        ],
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
            child: const Text('Preview'),
          ),
        ),
      ],
    );
    if (raw == null || raw.trim().isEmpty || !mounted) return;

    final preview = GodotImport.preview(raw);
    if (!preview.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cannot import: ${preview.error}')),
      );
      return;
    }

    final confirmed = await showStorybookDialog<bool>(
      context: context,
      icon: Icons.check_circle_outline_rounded,
      accent: QTalesColors.primary,
      title: 'Import this progress?',
      builder: (ctx) => Text(
        'Save version ${preview.version}\n'
        'Readers: ${preview.learnerNames.isEmpty ? preview.pairNames.join(' and ') : preview.learnerNames.join(', ')}\n'
        'Stories completed: ${preview.completedStories}\n'
        'Stars: ${preview.stars}   Coins: ${preview.coins}'
        '${preview.needsLearnerMigration ? '\n\nThis save has no learner records yet, so they will be created from the pair - the same upgrade the Godot app did.' : ''}',
        style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkSoft),
      ),
      actions: [
        Builder(
          builder: (ctx) => OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
        ),
        Builder(
          builder: (ctx) => FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Import'),
          ),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;

    try {
      final converted = GodotImport.convert(raw);
      final ok = widget.state.applyImportedSave(converted);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok ? 'Progress imported.' : 'That save could not be applied.',
          ),
        ),
      );
    } on FormatException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Cannot import: ${e.message}')));
      }
    }
  }

  Future<void> _confirmReset() async {
    final ok = await showStorybookDialog<bool>(
      context: context,
      icon: Icons.restart_alt_rounded,
      accent: QTalesColors.danger,
      title: 'Reset all progress?',
      builder: (ctx) => Text(
        'This cannot be undone. It clears every learner, story score, reward '
        'and avatar on this device.',
        style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkSoft),
      ),
      actions: [
        Builder(
          builder: (ctx) => OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
        ),
        Builder(
          builder: (ctx) => FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ),
      ],
    );
    if (ok == true) {
      widget.state.hardReset();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
      }
    }
  }
}
