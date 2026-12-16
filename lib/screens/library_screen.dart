import 'package:flutter/material.dart';

import '../ui/art/story_art.dart';
import '../ui/design/q_tales_tokens.dart';
import '../ui/design/reference_widgets.dart';
import '../ui/design/storybook_widgets.dart';
import '../state/learning_state.dart';
import '../ui/hub_nav.dart';

/// The library: every story in the journey, as illustrated story cards.
///
/// This is the reference's shelf composition - a tab strip, a compact grid of
/// painted covers with the story number and its state, and the countryside
/// strip at the foot - applied to the real eight sessions and the extra
/// practice story.
class LibraryScreen extends StatefulWidget {
  final LearningState state;
  const LibraryScreen({super.key, required this.state});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _filter = 'All';
  String _query = '';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => QTalesPage(
    title: 'Library',
    subtitle: 'Quezon Stories',
    art: 'books',
    tint: const Color(0xFFE8F2FC),
    scroll: false,
    padding: EdgeInsets.zero,
    bottomNavigationBar: const HubNav(selected: 1),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        _tabs(),
        const SizedBox(height: 9),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value.trim()),
            style: QTalesType.body.copyWith(fontSize: 13.5),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'Search stories...',
              hintStyle: QTalesType.body.copyWith(
                fontSize: 13.5,
                color: QTalesColors.inkMuted,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 20,
                color: QTalesColors.inkMuted,
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 38,
                minHeight: 38,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(
                  color: QTalesColors.warmBorder,
                  width: 1.3,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(
                  color: Color(0xFF3C7EB8),
                  width: 1.6,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.state,
            builder: (context, _) {
              final stories = widget.state.stories.where((s) {
                if (_query.isNotEmpty &&
                    !s.title.toLowerCase().contains(_query.toLowerCase())) {
                  return false;
                }
                return switch (_filter) {
                  'Ready' => s.contentReady,
                  'Content pending' => !s.contentReady,
                  'Completed' => widget.state.completedStories.contains(s.id),
                  _ => true,
                };
              }).toList();

              if (stories.isEmpty) {
                return const Center(
                  child: StorybookEmptyState(
                    icon: Icons.auto_stories_rounded,
                    title: 'Nothing here yet',
                    message: 'No stories match this filter.',
                  ),
                );
              }

              return ColoredBox(
                color: QTalesColors.paper,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 560 ? 3 : 2;
                    return SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(14, 2, 14, 14),
                      child: Column(
                        children: [
                          _grid(stories, columns),
                          const LandscapeFooter(height: 84),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    ),
  );

  Widget _tabs() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Row(
      children: [
        for (final f in const ['All', 'Ready', 'Content pending', 'Completed'])
          Padding(
            padding: const EdgeInsets.only(right: 7),
            child: Semantics(
              button: true,
              selected: _filter == f,
              child: PressableScale(
                onTap: () => setState(() => _filter = f),
                pressedScale: 0.96,
                child: AnimatedContainer(
                  duration: QTalesMotion.quick,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _filter == f
                        ? const Color(0xFF3C7EB8)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _filter == f
                          ? const Color(0xFF2C6FA8)
                          : QTalesColors.warmBorder,
                      width: 1.3,
                    ),
                  ),
                  child: Text(
                    f,
                    style: QTalesType.label.copyWith(
                      fontSize: 12.5,
                      color: _filter == f
                          ? Colors.white
                          : QTalesColors.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _grid(List stories, int columns) {
    final gap = 10.0;
    return Column(
      children: [
        for (var row = 0; row * columns < stories.length; row++)
          Padding(
            padding: EdgeInsets.only(bottom: gap),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var col = 0; col < columns; col++)
                  if (row * columns + col < stories.length) ...[
                    if (col > 0) SizedBox(width: gap),
                    Expanded(
                      child: _storyTile(
                        stories[row * columns + col],
                        row * columns + col,
                      ),
                    ),
                  ] else ...[
                    if (col > 0) SizedBox(width: gap),
                    const Expanded(child: SizedBox()),
                  ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _storyTile(dynamic s, int position) {
    final state = widget.state;
    final status = state.storyState(s.id as int);
    final done = state.completedStories.contains(s.id);
    final locked = status == 'locked';
    final pending = !(s.contentReady as bool);
    final palette = [
      (const Color(0xFFE8F8EC), const Color(0xFFB8E3C2)),
      (const Color(0xFFE8F2FC), const Color(0xFFBBD6EE)),
      (const Color(0xFFFFF6D8), const Color(0xFFEDDFAE)),
      (const Color(0xFFF3ECFB), const Color(0xFFD9C9EE)),
      (const Color(0xFFFDEBE4), const Color(0xFFF0CBB9)),
    ];
    final pair = palette[position % palette.length];
    final environment = (s.illustration as String).isEmpty
        ? s.environment as String
        : s.illustration as String;

    return IllustratedTile(
      title: s.title as String,
      art: StoryArtView(environment: environment, height: 78, radius: 0),
      background: pair.$1,
      border: pair.$2,
      artHeight: 78,
      badge: '${s.id}',
      dim: locked,
      onTap: locked
          ? null
          : () => Navigator.pushNamed(
              context,
              '/intro',
              arguments: {'story_id': s.id},
            ),
      foot: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done
                  ? const Color(0xFF2F8F4E)
                  : pending
                  ? const Color(0xFFC9971E)
                  : locked
                  ? const Color(0xFF9AA5B1)
                  : const Color(0xFF3C7EB8),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              done
                  ? 'Completed'
                  : locked
                  ? 'Locked'
                  : pending
                  ? 'Content pending'
                  : 'Ready to read',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: QTalesType.caption.copyWith(
                fontSize: 10,
                color: QTalesColors.inkMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
