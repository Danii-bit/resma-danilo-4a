import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import '../ui/art/story_art.dart';
import '../ui/design/q_tales_tokens.dart';
import '../ui/design/reference_widgets.dart';
import '../ui/design/storybook_widgets.dart';
import '../ui/word_help_panel.dart';
import '../games/answer_shuffle.dart';
import '../games/game_shell.dart';
import '../models/app_models.dart';
import '../data/word_help_glossary.dart';
import '../services/translation_service.dart';
import '../services/sound_service.dart';
import '../services/word_audio_service.dart';
import '../state/learning_state.dart';
import '../ui/learner_switch.dart';
import '../ui/storybook_page.dart';

/// The reading step of the journey.
///
/// Everything here is about one child, one page at a time: a clear position in
/// the story, every word tappable for a simple meaning and a short spoken
/// pronunciation, and a word list they can revisit without leaving the page.
/// Nothing on this screen gates anything.
class StoryReaderScreen extends StatefulWidget {
  final LearningState state;
  const StoryReaderScreen({super.key, required this.state});

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  late int storyId;
  int page = 0;

  /// The EXPLORE step: the comprehension questions the learner answers after
  /// reading the story. -1 means the check has not started yet.
  int _checkIndex = -1;
  final List<bool> _checkAnswers = [];
  int _checkAttemptSeed = 0;
  ShuffledOptions? _checkOptions;
  int _checkOptionsIndex = -1;

  /// One recognizer per tappable word. They are rebuilt only when the page
  /// changes, so a rebuild elsewhere in the app never re-creates them.
  List<TapGestureRecognizer> _recognizers = [];
  TextSpan? _span;
  int _spanPage = -1;

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    storyId = (args is Map && args['story_id'] is int)
        ? args['story_id'] as int
        : 1;
  }

  bool get _reduceMotion =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  bool _compact(BuildContext context) {
    final media = MediaQuery.of(context);
    return media.size.width < 380 || media.textScaler.scale(1) > 1.15;
  }

  /// A key word from the story's word list.
  void _openWord(VocabularyItem item) {
    widget.state.noteVocabulary(item.word);
    final gloss = lookupWordHelp(item.word);
    _showWordDialog(
      word: item.word,
      meaning: gloss?.english ?? item.meaning,
      example: item.example,
      filipino: gloss?.filipino ?? item.filipino,
      cebuano: gloss?.cebuano ?? item.cebuano,
      gloss: gloss,
    );
  }

  /// Any other word on the page.
  void _openEverydayWord(String word) {
    final gloss = lookupWordHelp(word);
    final meaning =
        gloss?.english ??
        _helpFor(word) ??
        'A meaning for this word is not ready yet.';
    _showWordDialog(
      word: word,
      meaning: meaning,
      filipino: gloss?.filipino,
      cebuano: gloss?.cebuano,
      gloss: gloss,
    );
  }

  VocabularyItem? _vocabFor(String token) {
    final key = token.toLowerCase();
    for (final v
        in widget.state.story(storyId)?.vocabulary ??
            const <VocabularyItem>[]) {
      if (v.word.toLowerCase() == key) return v;
    }
    return null;
  }

  String? _helpFor(String token) {
    final help =
        widget.state.story(storyId)?.wordHelp ?? const <String, String>{};
    final key = token.toLowerCase();
    return help[key] ??
        (key.endsWith("'s") ? help[key.substring(0, key.length - 2)] : null);
  }

  /// The translations for a word.
  ///
  /// The session's own vocabulary card wins, because the session documents
  /// supply the Filipino and the Cebuano for their target words. The shared
  /// table is the fallback.
  ({String filipino, String cebuano, String note}) _translationsFor(
    String word,
  ) {
    for (final v
        in widget.state.story(storyId)?.vocabulary ??
            const <VocabularyItem>[]) {
      if (v.word.toLowerCase() == word.toLowerCase() &&
          (v.filipino.isNotEmpty || v.cebuano.isNotEmpty)) {
        return (filipino: v.filipino, cebuano: v.cebuano, note: v.meaning);
      }
    }
    final entry = TranslationService.lookup(word);
    return (
      filipino: '',
      cebuano: entry?.cebuano ?? '',
      note: entry?.note ?? '',
    );
  }

  void _showWordDialog({
    required String word,
    required String meaning,
    String example = '',
    String? filipino,
    String? cebuano,
    WordHelpGloss? gloss,
  }) {
    final translation = gloss == null
        ? _translationsFor(word)
        : (
            filipino: gloss.filipino,
            cebuano: gloss.cebuano,
            note: gloss.review == WordHelpReview.needsReview
                ? 'Filipino and Cebuano wording should be checked by a fluent reader.'
                : '',
          );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: QTalesColors.inkStrong.withValues(alpha: 0.55),
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.88,
        ),
        child: WordHelpPanel(
          word: word,
          english: meaning,
          filipino: translation.filipino,
          cebuano: translation.cebuano,
          note: translation.note,
          example: example,
          onSpeak: () => WordAudioService.instance.speak(word),
          onClose: () => Navigator.pop(ctx),
          onDone: () => Navigator.pop(ctx),
        ),
      ),
    );
  }

  void _showWordList() {
    final s = widget.state.story(storyId);
    final vocab = s?.vocabulary ?? const <VocabularyItem>[];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: QTalesColors.surface,
      builder: (ctx) => _WordListSheet(
        title: s?.title ?? 'this story',
        words: vocab,
        onOpen: (v) {
          Navigator.pop(ctx);
          _openWord(v);
        },
      ),
    );
  }

  /// True when the story still has its comprehension questions to answer.
  bool _checkPending(StoryData s) =>
      s.exploreQuestions.isNotEmpty && _checkIndex < s.exploreQuestions.length;

  /// Starts or continues the story check.
  void _startCheck() {
    if (_checkIndex < 0) {
      setState(() {
        _checkIndex = 0;
        _checkAnswers.clear();
        _checkAttemptSeed = DateTime.now().microsecondsSinceEpoch ^ (storyId * 9973);
        _checkOptions = null;
        _checkOptionsIndex = -1;
      });
    }
  }

  ShuffledOptions _currentCheckOptions(ActivityData q) {
    if (_checkOptions != null && _checkOptionsIndex == _checkIndex) {
      return _checkOptions!;
    }
    _checkOptionsIndex = _checkIndex;
    return _checkOptions = shuffleAnswerOptions(
      options: q.choices,
      answerIndex: q.answer,
      random: Random(_checkAttemptSeed ^ (_checkIndex + 1) * 10007 ^ q.id.hashCode),
    );
  }

  /// Answers one comprehension question and moves on.
  Future<void> _answerCheck(int i) async {
    final s = widget.state.story(storyId);
    if (s == null || _checkIndex < 0) return;
    final q = s.exploreQuestions[_checkIndex];
    // The options were shuffled once for this active question in this attempt.
    // The correct position comes from the same shuffled list the child saw.
    final shuffledChoices = _currentCheckOptions(q);
    final correct = i == shuffledChoices.correctIndex;
    final correctText = q.choices[q.answer];
    final selectedText = i >= 0 && i < shuffledChoices.options.length ? shuffledChoices.options[i] : '';

    if (correct) {
      SoundService.correct();
    } else {
      SoundService.incorrect();
    }
    final skill = q.skill.isEmpty ? q.type : q.skill;
    widget.state.recordAnswer(
      storyId: storyId,
      activityId: q.id,
      skill: skill,
      type: q.type,
      correct: correct,
      studentId: widget.state.resolveLearner(),
      selectedAnswer: selectedText,
      correctAnswer: correctText,
      pointsEarned: correct ? 1 : 0,
    );
    final explanation = q.explanation.isEmpty ? '' : q.explanation;
    final body = !correct
        ? [
            if (selectedText.isNotEmpty) 'Your answer: $selectedText',
            'Correct answer: $correctText',
            if (explanation.isNotEmpty) explanation,
          ].join('\n\n')
        : (explanation.isNotEmpty ? explanation : 'That is right.');

    await showStorybookDialog<void>(
      context: context,
      icon: correct ? Icons.star_rounded : Icons.lightbulb_rounded,
      accent: correct ? QTalesColors.goldDeep : QTalesColors.primary,
      title: correct ? 'Well read!' : 'Not quite',
      builder: (ctx) => Text(
        body,
        style: QTalesType.body.copyWith(color: QTalesColors.inkSoft),
      ),
      actions: [
        Builder(
          builder: (ctx) => FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Continue'),
          ),
        ),
      ],
    );
    if (!mounted) return;
    // Single attempt: proceed after both correct and incorrect (recorded above).
    setState(() {
      _checkAnswers.add(correct);
      _checkOptions = null;
      _checkOptionsIndex = -1;
      if (_checkIndex + 1 >= s.exploreQuestions.length) {
        _checkIndex = s.exploreQuestions.length;
      } else {
        _checkIndex++;
      }
    });
  }

  /// The comprehension questions of the EXPLORE step.
  Widget _checkBody(StoryData s) {
    final count = s.exploreQuestions.length;
    final q = s.exploreQuestions[_checkIndex];
    final options = _currentCheckOptions(q).options;
    final position = _checkIndex + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const StorybookIconTile(
              icon: Icons.quiz_rounded,
              foreground: QTalesColors.secondaryDeep,
              background: QTalesColors.secondarySoft,
            ),
            const SizedBox(width: QTalesSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'STORY CHECK',
                    style: QTalesType.overline.copyWith(
                      color: QTalesColors.primary,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: QTalesSpace.xxs),
                  Text(
                    'Question $position of $count',
                    style: QTalesType.titleSmall.copyWith(
                      color: QTalesColors.inkStrong,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: QTalesSpace.md),
        StorybookProgressRail(value: position / count, height: 7),
        const SizedBox(height: QTalesSpace.lg),
        Text(
          q.prompt,
          style: QTalesType.question.copyWith(color: QTalesColors.inkStrong),
        ),
        const SizedBox(height: QTalesSpace.md),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
            children: [
              for (var i = 0; i < options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
                  child: StorybookOptionCard(
                    label: options[i],
                    onTap: () => _answerCheck(i),
                    leading: GameLetterBadge(letter: i),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _next(int pageCount) {
    if (page < pageCount - 1) {
      setState(() => page++);
    }
  }

  void _previous() {
    if (page > 0) setState(() => page--);
  }

  void _takeActivities() {
    Navigator.pushReplacementNamed(
      context,
      '/activity',
      arguments: {
        'story_id': storyId,
        'index': 0,
        'results': <Map<String, dynamic>>[],
      },
    );
  }

  /// Every word on the page is tappable, and no word is styled differently:
  /// the old highlight went away when word help became available for all
  /// words. The tapped word is explained instead.
  ///
  /// The spans (and their gesture recognizers) are cached per page, so the
  /// reader is not rebuilt on every app-level state change.
  TextSpan _tappableText(String text, int pageIndex) {
    final cached = _span;
    if (cached != null && _spanPage == pageIndex) return cached;

    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers = [];
    final re = RegExp(r"[A-Za-z]+(?:'[A-Za-z]+)*");
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final m in re.allMatches(text)) {
      if (m.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, m.start)));
      }
      final token = m.group(0)!;
      final item = _vocabFor(token);
      final recognizer = TapGestureRecognizer()
        ..onTap = () =>
            item != null ? _openWord(item) : _openEverydayWord(token);
      _recognizers.add(recognizer);
      spans.add(TextSpan(text: token, recognizer: recognizer));
      cursor = m.end;
    }
    if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));
    final result = TextSpan(
      style: const TextStyle(color: QTalesColors.inkStrong),
      children: spans,
    );
    _span = result;
    _spanPage = pageIndex;
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.story(storyId);
    if (s == null) {
      return const Scaffold(body: Center(child: Text('Story not found')));
    }
    final pages = s.pages;
    if (pages.isEmpty) {
      // Sessions 4-8 are registered, but their stories have not been supplied.
      // Say exactly that rather than showing an empty page or a generic error.
      return Scaffold(
        backgroundColor: QTalesColors.paper,
        appBar: StorybookAppBar(title: s.title, overline: 'READING'),
        body: ColoredBox(
          color: QTalesColors.paper,
          child: Center(
            child: StorybookEmptyState(
              icon: Icons.hourglass_top_rounded,
              title: s.isAwaitingSource
                  ? 'This story is not ready yet'
                  : 'No story pages here',
              message: s.contentNote.isEmpty
                  ? 'The story text has not been added yet.'
                  : s.contentNote,
              action: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.map_outlined, size: 20),
                label: const Text('Back'),
              ),
            ),
          ),
        ),
      );
    }
    if (page >= pages.length) page = pages.length - 1;
    final p = pages[page];
    final last = page == pages.length - 1;
    final compact = _compact(context);
    final checkPending = _checkPending(s);
    final checkInProgress = _checkIndex >= 0 && _checkIndex < s.exploreQuestions.length;

    final String primaryLabel;
    final IconData primaryIcon;
    final VoidCallback? onPrimary;
    if (!last) {
      primaryLabel = 'Next';
      primaryIcon = Icons.chevron_right_rounded;
      onPrimary = () => _next(pages.length);
    } else if (!s.contentReady) {
      primaryLabel = 'Back';
      primaryIcon = Icons.map_outlined;
      onPrimary = () => Navigator.pop(context);
    } else if (checkInProgress) {
      primaryLabel = 'Pick an answer';
      primaryIcon = Icons.touch_app_rounded;
      onPrimary = null;
    } else if (checkPending) {
      primaryLabel = 'Story Check';
      primaryIcon = Icons.quiz_rounded;
      onPrimary = _startCheck;
    } else {
      primaryLabel = 'Take Activities';
      primaryIcon = Icons.arrow_forward_rounded;
      onPrimary = _takeActivities;
    }

    // At large accessibility text the pill loses its label so the page
    // counter and the progress rail keep their room.
    final bigText = MediaQuery.textScalerOf(context).scale(12) > 17;

    Widget wordHelpButton() => Tooltip(
      message: 'Word list',
      child: Semantics(
        button: true,
        label: 'Word Help',
        child: PressableScale(
          onTap: _showWordList,
          pressedScale: 0.94,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: bigText ? 6 : 8,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF3C86C6),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: const Color(0xFF2C6FA8), width: 1.2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  size: 13,
                  color: Colors.white,
                ),
                if (!bigText) ...[
                  const SizedBox(width: 4),
                  Text(
                    'Word Help',
                    style: QTalesType.label.copyWith(
                      fontSize: 10.5,
                      color: Colors.white,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    final environment = p.illustration.isEmpty ? s.illustration : p.illustration;

    return Scaffold(
      backgroundColor: QTalesColors.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            QTalesHeader(
              title: s.title,
              subtitle: 'Reading \u2022 ${s.location}',
              artWidget: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 46,
                  height: 34,
                  child: StoryArtView(
                    environment: environment,
                    height: 34,
                    radius: 0,
                  ),
                ),
              ),
              trailing: LearnerSwitch(state: widget.state, showLabel: false),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: QTalesMetrics.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Page ${page + 1} of ${pages.length}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: QTalesType.label.copyWith(
                                  fontSize: 12,
                                  color: QTalesColors.inkSoft,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: StorybookProgressRail(
                                value: (page + 1) / pages.length,
                                height: 7,
                                color: const Color(0xFF2F8F4E),
                              ),
                            ),
                            if (s.vocabulary.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              wordHelpButton(),
                            ],
                          ],
                        ),
                      ),
                      Expanded(
                        child: checkInProgress
                            ? Padding(
                                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                                child: _checkBody(s),
                              )
                            : GestureDetector(
                                // Swipe like a real book, but the buttons always
                                // work too.
                                onHorizontalDragEnd: (d) {
                                  final v = d.primaryVelocity ?? 0;
                                  if (v < -60) _next(pages.length);
                                  if (v > 60) _previous();
                                },
                                child: SingleChildScrollView(
                                  physics: const ClampingScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _ReaderHero(
                                        environment: environment,
                                        height: compact ? 108 : 152,
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.touch_app_outlined,
                                            size: 14,
                                            color: QTalesColors.primary,
                                          ),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              'Tap any word to see what it means.',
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
                                      const SizedBox(height: 8),
                                      AnimatedSwitcher(
                                        duration: _reduceMotion
                                            ? Duration.zero
                                            : QTalesMotion.standard,
                                        switchInCurve: QTalesMotion.enter,
                                        transitionBuilder: (child, anim) =>
                                            FadeTransition(
                                              opacity: anim,
                                              child: SlideTransition(
                                                position: Tween(
                                                  begin: const Offset(0.04, 0),
                                                  end: Offset.zero,
                                                ).animate(anim),
                                                child: child,
                                              ),
                                            ),
                                        child: Container(
                                          key: ValueKey('page-$page'),
                                          width: double.infinity,
                                          padding: const EdgeInsets.fromLTRB(
                                            16,
                                            14,
                                            16,
                                            18,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(
                                              color: QTalesColors.warmBorder,
                                              width: 1.3,
                                            ),
                                            boxShadow: QTalesShadow.card,
                                          ),
                                          child: Text.rich(
                                            _tappableText(p.text, page),
                                            style: QTalesType.reading.copyWith(
                                              fontSize: 17.5,
                                              height: 1.65,
                                              color: QTalesColors.inkStrong,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                      if (s.vocabulary.isNotEmpty)
                        SizedBox(
                          height: 38,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            children: [
                              for (final v in s.vocabulary)
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: Semantics(
                                    button: true,
                                    label: 'Word ${v.word}. ${v.meaning}',
                                    onTap: () => _openWord(v),
                                    child: ExcludeSemantics(
                                      child: PressableScale(
                                        onTap: () => _openWord(v),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFF7DC),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: const Color(0xFFEFD79A),
                                              width: 1.2,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.auto_stories_rounded,
                                                size: 12,
                                                color: Color(0xFF8A5A20),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                v.word,
                                                style: QTalesType.label.copyWith(
                                                  fontSize: 11.5,
                                                  color: const Color(0xFF8A5A20),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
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
            ),
          ],
        ),
      ),
      bottomNavigationBar: _ReaderBottomBar(
        isFirstPage: page == 0,
        primaryLabel: primaryLabel,
        primaryIcon: primaryIcon,
        onPrevious: _previous,
        onPrimary: onPrimary,
      ),
    );
  }
}

/// The story illustration: the page's own scene when it has one.
class _ReaderHero extends StatelessWidget {
  final String environment;
  final double height;

  const _ReaderHero({required this.environment, required this.height});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: QTalesColors.warmBorder, width: 1.3),
      boxShadow: QTalesShadow.card,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: Stack(
        children: [
          StoryArtView(environment: environment, height: height, radius: 0),
          Positioned(
            left: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_stories_rounded,
                    size: 12,
                    color: QTalesColors.inkStrong,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'READING',
                    style: QTalesType.caption.copyWith(
                      fontSize: 9.5,
                      letterSpacing: 0.9,
                      fontWeight: FontWeight.w800,
                      color: QTalesColors.inkStrong,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The anchored action bar: quiet navigation on the left, one colourful next
/// step on the right.
class _ReaderBottomBar extends StatelessWidget {
  final bool isFirstPage;
  final String primaryLabel;
  final IconData primaryIcon;
  final VoidCallback onPrevious;
  final VoidCallback? onPrimary;

  const _ReaderBottomBar({
    required this.isFirstPage,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrevious,
    required this.onPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final compact =
        media.size.width < 380 || media.textScaler.scale(1) > 1.15;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: QTalesColors.warmBorder, width: 1.2),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              if (compact)
                StorybookIconButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'Previous',
                  onPressed: isFirstPage ? null : onPrevious,
                )
              else
                SizedBox(
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: isFirstPage ? null : onPrevious,
                    icon: const Icon(Icons.chevron_left_rounded, size: 20),
                    label: const Text('Previous'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: QTalesColors.inkStrong,
                      side: const BorderSide(
                        color: QTalesColors.warmBorderStrong,
                        width: 1.4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              SizedBox(width: compact ? 8 : 10),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: FilledButton.icon(
                    onPressed: onPrimary,
                    icon: Icon(primaryIcon, size: 20),
                    label: Text(primaryLabel),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2F8F4E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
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

/// The word list sheet: the key words from the story, each opening the full
/// word panel.
class _WordListSheet extends StatelessWidget {
  final String title;
  final List<VocabularyItem> words;
  final ValueChanged<VocabularyItem> onOpen;

  const _WordListSheet({
    required this.title,
    required this.words,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.72,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              QTalesSpace.lg,
              QTalesSpace.xs,
              QTalesSpace.lg,
              QTalesSpace.md,
            ),
            child: Row(
              children: [
                const StorybookIconTile(
                  icon: Icons.menu_book_rounded,
                  foreground: QTalesColors.primary,
                  background: QTalesColors.primarySoft,
                ),
                const SizedBox(width: QTalesSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Word list',
                        style: QTalesType.headline.copyWith(
                          fontSize: 22,
                          color: QTalesColors.inkStrong,
                        ),
                      ),
                      const SizedBox(height: QTalesSpace.xxs),
                      Text(
                        '${words.length} key words from "$title"',
                        overflow: TextOverflow.ellipsis,
                        style: QTalesType.caption.copyWith(
                          color: QTalesColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              QTalesSpace.lg,
              0,
              QTalesSpace.lg,
              QTalesSpace.md,
            ),
            child: Text(
              'Key words from "$title". '
              'Open a word to see what it means and hear it.',
              style: QTalesType.bodySmall.copyWith(
                color: QTalesColors.inkMuted,
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: words.isEmpty
                ? const StorybookEmptyState(
                    icon: Icons.auto_stories_rounded,
                    title: 'No words yet',
                    message: 'This story has no word list yet.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      QTalesSpace.lg,
                      QTalesSpace.md,
                      QTalesSpace.lg,
                      QTalesSpace.xl,
                    ),
                    itemCount: words.length,
                    itemBuilder: (ctx, i) {
                      final v = words[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: QTalesSpace.sm),
                        child: _WordListRow(word: v, onTap: () => onOpen(v)),
                      );
                    },
                  ),
          ),
        ],
      ),
    ),
  );
}

/// One key word row in the sheet.
class _WordListRow extends StatelessWidget {
  final VocabularyItem word;
  final VoidCallback onTap;

  const _WordListRow({required this.word, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final translation = TranslationService.hasTranslation(word.word)
        ? TranslationService.translate(word.word)
        : null;
    return Semantics(
      button: true,
      label: 'Open ${word.word}. ${word.meaning}',
      child: PressableScale(
        onTap: onTap,
        radius: QTalesRadius.md,
        child: Container(
          padding: const EdgeInsets.all(QTalesSpace.md),
          decoration: BoxDecoration(
            color: QTalesColors.surfaceMuted,
            borderRadius: BorderRadius.circular(QTalesRadius.md),
            border: Border.all(
              color: QTalesColors.border,
              width: QTalesMetrics.borderWidth,
            ),
          ),
          child: Row(
            children: [
              const StorybookIconTile(
                icon: Icons.menu_book_rounded,
                foreground: QTalesColors.primary,
                background: QTalesColors.primarySoft,
                size: 34,
              ),
              const SizedBox(width: QTalesSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word.word,
                      style: QTalesType.titleSmall.copyWith(
                        color: QTalesColors.inkStrong,
                      ),
                    ),
                    Text(
                      word.meaning,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: QTalesType.bodySmall.copyWith(
                        color: QTalesColors.inkSoft,
                      ),
                    ),
                    if (translation != null) ...[
                      const SizedBox(height: QTalesSpace.xxs),
                      Text(
                        translation,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: QTalesType.bodySmall.copyWith(
                          color: QTalesColors.primaryDeep,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: QTalesSpace.xs),
              const Icon(
                Icons.chevron_right_rounded,
                color: QTalesColors.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
