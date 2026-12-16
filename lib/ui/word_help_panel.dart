/// The Word Help panel, laid out like the reference vocabulary card.
///
/// One big word, its three languages side by side, pronunciation, and a short
/// illustrated tip. The translations and the pronunciation come from the same
/// services the reader has always used.
library;

import 'package:flutter/material.dart';

import 'art/storybook_scenes.dart';
import 'design/q_tales_tokens.dart';
import 'design/storybook_widgets.dart';

class WordHelpPanel extends StatelessWidget {
  final String word;
  final String english;
  final String filipino;
  final String cebuano;
  final String note;
  final String example;
  final VoidCallback onSpeak;
  final VoidCallback onClose;
  final VoidCallback onDone;

  const WordHelpPanel({
    super.key,
    required this.word,
    required this.english,
    required this.filipino,
    required this.cebuano,
    required this.note,
    required this.example,
    required this.onSpeak,
    required this.onClose,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
            child: Row(
              children: [
                const ObjectArt(name: 'books', size: 26),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Word Help',
                    style: QTalesType.title.copyWith(
                      fontSize: 18,
                      color: QTalesColors.inkStrong,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'Close word help',
                  child: PressableScale(
                    onTap: onClose,
                    pressedScale: 0.9,
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.close_rounded,
                        size: 22,
                        color: QTalesColors.inkMuted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _wordCard(),
                  const SizedBox(height: 10),
                  _languages(),
                  if (note.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      note,
                      style: QTalesType.caption.copyWith(
                        color: QTalesColors.inkMuted,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  if (example.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Example',
                      style: QTalesType.caption.copyWith(
                        color: QTalesColors.inkMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBF0),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: QTalesColors.warmBorder,
                          width: 1.2,
                        ),
                      ),
                      child: Text(
                        example,
                        style: QTalesType.bodySmall.copyWith(
                          fontStyle: FontStyle.italic,
                          color: QTalesColors.inkSoft,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 46,
                    child: PressableScale(
                      onTap: onSpeak,
                      pressedScale: 0.98,
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3C86C6),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF2C6FA8),
                            width: 1.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x332C6FA8),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Play Pronunciation',
                              style: QTalesType.titleSmall.copyWith(
                                fontSize: 15.5,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 9,
                    ),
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
                        const ObjectArt(name: 'sun', size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tap any word you do not understand to see its '
                            'meaning in English, Filipino, and Cebuano.',
                            style: QTalesType.caption.copyWith(
                              fontSize: 11,
                              color: const Color(0xFF8A5A20),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: FilledButton(
                      onPressed: onDone,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2F8F4E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Got it'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _wordCard() => Container(
    padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF4FD),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFBFD8EE), width: 1.4),
    ),
    child: Row(
      children: [
        Semantics(
          button: true,
          label: 'Hear $word',
          child: PressableScale(
            onTap: onSpeak,
            pressedScale: 0.9,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF3C86C6),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF2C6FA8), width: 1.4),
              ),
              child: const Icon(Icons.volume_up, size: 18, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                word,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: QTalesType.headline.copyWith(
                  fontSize: 24,
                  color: QTalesColors.inkStrong,
                ),
              ),
              Text(
                'Word helper',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: QTalesType.caption.copyWith(
                  color: QTalesColors.inkMuted,
                  fontSize: 10.5,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        const Icon(
          Icons.bookmark_border_rounded,
          size: 20,
          color: Color(0xFF7FA0BB),
        ),
      ],
    ),
  );

  Widget _languages() {
    final columns = [
      ('English', english, const Color(0xFF3C86C6), const Color(0xFFEAF4FD)),
      ('Filipino', filipino, const Color(0xFF2F8F4E), const Color(0xFFE8F8EC)),
      ('Cebuano', cebuano, const Color(0xFF8A5A20), const Color(0xFFFFF7DC)),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < columns.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                decoration: BoxDecoration(
                  color: columns[i].$4,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: columns[i].$3.withValues(alpha: 0.30),
                    width: 1.1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      columns[i].$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: QTalesType.caption.copyWith(
                        fontSize: 9.5,
                        letterSpacing: 0.4,
                        fontWeight: FontWeight.w800,
                        color: columns[i].$3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      columns[i].$2,
                      style: QTalesType.bodySmall.copyWith(
                        fontSize: 12,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: QTalesColors.inkStrong,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
