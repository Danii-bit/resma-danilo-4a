import 'dart:math';

import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';
import '../ui/illustration_view.dart';

import 'answer_shuffle.dart';
import 'game_shell.dart';
import '../services/game_session.dart';

/// Put the Pictures in Order - session 3's PLAY game.
///
/// Four illustrated story cards and four numbered spaces. The learner taps a
/// card and then the space it belongs in, checks the order, and can fix any
/// mistake. The pictures come from the session's own story, so the order can
/// only be known by remembering what happened.
class PictureOrderGame extends StatefulWidget {
  final Map<String, dynamic> block;
  final GameSession session;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  const PictureOrderGame({
    super.key,
    required this.block,
    required this.session,
    required this.onComplete,
    required this.onExit,
  });

  @override
  State<PictureOrderGame> createState() => _PictureOrderGameState();
}

class _PictureOrderGameState extends State<PictureOrderGame> {
  late final List<Map<String, dynamic>> cards;
  late final List<Map<String, dynamic>> questions;
  late final int _attemptSeed;

  /// The card id placed in each numbered space, or empty.
  final List<String> _slots = [];

  /// The order the cards are dealt in, which is not the answer order.
  late final List<Map<String, dynamic>> _deck;

  int _questionIndex = 0;
  int _hintsLeft = 3;
  int _placements = 0;
  bool _asking = false;
  String? _selected;
  final Map<int, ShuffledOptions> _qOpts = {};

  @override
  void initState() {
    super.initState();
    cards = _list(widget.block['cards']);
    questions = _list(widget.block['questions']);
    _attemptSeed = DateTime.now().microsecondsSinceEpoch ^ cards.length * 7919;
    _deck = shuffled(cards, random: Random(_attemptSeed));
    _slots.addAll(List<String>.filled(cards.length, ''));
  }

  List<Map<String, dynamic>> _list(Object? value) {
    if (value is! List) return const [];
    return value
        .map(
          (e) => Map<String, dynamic>.from(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  Map<String, dynamic>? _cardById(String id) {
    for (final c in cards) {
      if ('${c['id']}' == id) return c;
    }
    return null;
  }

  void _selectCard(Map<String, dynamic> card) {
    final id = '${card['id']}';
    if (_slots.contains(id)) return;
    setState(() => _selected = _selected == id ? null : id);
  }

  void _place(int slot) {
    final id = _selected;
    if (id == null) return;
    final occupant = _slots[slot];
    setState(() {
      if (occupant.isNotEmpty) {
        // Put the card that was here back on the table.
        _slots[slot] = id;
      } else {
        _slots[slot] = id;
        _placements++;
      }
      _selected = null;
    });
  }

  void _clearAll() {
    setState(() {
      for (var i = 0; i < _slots.length; i++) {
        _slots[i] = '';
      }
      _placements = 0;
      _selected = null;
    });
  }

  Future<void> _check() async {
    final correct = _isCorrect();
    // Award per-picture points on correct; record misses on incorrect (single attempt).
    for (var i = 0; i < cards.length; i++) {
      if (correct) {
        widget.session.hit();
      } else {
        widget.session.miss();
      }
    }
    if (!widget.session.skills.contains('ordering')) {
      widget.session.skills.add('ordering');
    }
    final correctOrder = cards
        .map((c) => '${c['label']}: ${c['text']}')
        .join('\n');
    await showGameFeedback(
      context,
      correct: correct,
      title: correct ? 'The order is right!' : 'Order recorded',
      explanation: correct
          ? 'The pictures are in the order the story happened. Now answer the story questions.'
          : 'Your order was recorded.\n\nCorrect order:\n$correctOrder\n\nContinue to the story questions.',
      buttonLabel: 'Continue',
    );
    if (!mounted) return;
    // Single attempt: proceed after correct or incorrect.
    if (questions.isEmpty) {
      widget.onComplete();
      return;
    }
    setState(() {
      _asking = true;
      _questionIndex = 0;
    });
  }

  bool _isCorrect() {
    for (var i = 0; i < _slots.length; i++) {
      final card = _cardById(_slots[i]);
      if (card == null) return false;
      if ('${card['label']}' != String.fromCharCode(65 + i)) return false;
    }
    return true;
  }

  void _hint() {
    if (_hintsLeft <= 0) return;
    setState(() => _hintsLeft--);
    widget.session.useHint();
    final first = cards.isEmpty ? null : cards.first;
    showGameFeedback(
      context,
      correct: false,
      title: 'Hint',
      explanation: first == null
          ? 'Think about the order of the events.'
          : 'The first picture is "${first['text']}". What happened before '
                'that?',
      buttonLabel: 'Keep looking',
    );
  }

  Future<void> _answerQuestion(int i) async {
    final q = questions[_questionIndex];
    final opts = _options(q);
    final ok = i == opts.correctIndex;
    if (ok) {
      widget.session.hit();
    } else {
      widget.session.miss();
    }
    final skill = '${q['skill'] ?? 'ordering'}';
    if (!widget.session.skills.contains(skill)) {
      widget.session.skills.add(skill);
    }
    final selectedText = i >= 0 && i < opts.options.length
        ? opts.options[i]
        : '';
    final correctText =
        opts.correctIndex >= 0 && opts.correctIndex < opts.options.length
        ? opts.options[opts.correctIndex]
        : '';
    await showGameFeedback(
      context,
      correct: ok,
      title: ok ? 'Correct!' : 'Not quite',
      explanation: ok
          ? '${q['explanation'] ?? ''}'
          : [
              if (selectedText.isNotEmpty) 'Your answer: $selectedText',
              if (correctText.isNotEmpty) 'Correct answer: $correctText',
              '${q['explanation'] ?? ''}',
            ].where((s) => s.isNotEmpty).join('\n\n'),
      buttonLabel: 'Continue',
    );
    if (!mounted) return;
    // Single attempt: proceed after correct or incorrect.
    if (_questionIndex + 1 >= questions.length) {
      setState(() => _asking = false);
      widget.onComplete();
    } else {
      setState(() {
        _questionIndex++;
        _asking = true;
      });
    }
  }

  ShuffledOptions _options(Map<String, dynamic> q) {
    return _qOpts.putIfAbsent(_questionIndex, () {
      final raw =
          (q['choices'] as List?)?.map((e) => '$e').toList() ??
          const <String>[];
      return shuffleAnswerOptions(
        options: raw,
        answerIndex: q['answer'] as int? ?? 0,
        random: Random(
          _attemptSeed ^ (_questionIndex + 1) * 10007 ^ q.hashCode,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final def = widget.session.definition;
    return GameShell(
      def: def,
      session: widget.session,
      round: _asking ? _questionIndex : 0,
      totalRounds: questions.isEmpty ? 1 : questions.length + 1,
      hintsLeft: _hintsLeft,
      hintLabel: 'Hint',
      onHintPressed: _hint,
      onExit: widget.onExit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.block['title'] ?? 'Put the Pictures in Order'}',
            style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
          ),
          const SizedBox(height: QTalesSpace.sm),
          Text(
            '${widget.block['intro'] ?? ''}',
            style: QTalesType.bodySmall.copyWith(color: QTalesColors.inkMuted),
          ),
          const SizedBox(height: QTalesSpace.md),
          if (_asking && _questionIndex < questions.length) ...[
            Text(
              '${questions[_questionIndex]['prompt'] ?? ''}',
              style: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
            ),
            const SizedBox(height: QTalesSpace.md),
            for (
              var i = 0;
              i < _options(questions[_questionIndex]).options.length;
              i++
            )
              optionCard(
                _options(questions[_questionIndex]).options[i],
                onTap: () => _answerQuestion(i),
                letter: i,
              ),
          ] else ...[
            _slotGrid(),
            const SizedBox(height: QTalesSpace.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _placements == 0 ? null : _clearAll,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Try again'),
                  ),
                ),
                const SizedBox(width: QTalesSpace.sm),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _placements == _slots.length ? _check : null,
                    icon: const Icon(Icons.check_rounded, size: 20),
                    label: const Text('Check Order'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: QTalesSpace.lg),
            Text(
              'Tap a picture, then tap the space where it belongs.',
              style: QTalesType.caption.copyWith(color: QTalesColors.inkMuted),
            ),
            const SizedBox(height: QTalesSpace.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final card in _deck)
                  if (!_slots.contains('${card['id']}')) _deckChip(card),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// The numbered picture tiles of the reference: a 2 x 2 grid of framed
  /// scenes, each carrying its own step number.
  Widget _slotGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final width = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < _slots.length; i++)
              SizedBox(width: width, child: _slotTile(i)),
          ],
        );
      },
    );
  }

  Widget _slotTile(int index) {
    final id = _slots[index];
    final card = id.isEmpty ? null : _cardById(id);
    return InkWell(
      onTap: () => _place(index),
      borderRadius: BorderRadius.circular(QTalesRadius.md),
      child: Container(
        height: 132,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: card == null ? QTalesColors.cream : QTalesColors.card,
          borderRadius: BorderRadius.circular(QTalesRadius.md),
          border: Border.all(
            color: card == null ? QTalesColors.border : QTalesColors.teal,
            width: 1.6,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (card == null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'Place a picture here',
                    textAlign: TextAlign.center,
                    style: QTalesType.bodySmall.copyWith(
                      fontSize: 11.5,
                      color: QTalesColors.inkMuted,
                    ),
                  ),
                ),
              )
            else
              Column(
                children: [
                  Expanded(
                    child: EnvironmentIllustration(
                      environment: '${card['illustration'] ?? 'church'}',
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(8, 5, 8, 6),
                    color: Colors.white,
                    child: Text(
                      '${card['text']}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: QTalesType.bodySmall.copyWith(
                        fontSize: 11,
                        color: QTalesColors.inkStrong,
                      ),
                    ),
                  ),
                ],
              ),
            Positioned(
              top: 7,
              left: 7,
              child: Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: card == null ? Colors.white : QTalesColors.goldSoft,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: card == null
                        ? QTalesColors.warmBorder
                        : QTalesColors.goldDeep,
                    width: 1.4,
                  ),
                ),
                child: Text(
                  '${index + 1}',
                  style: QTalesType.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: QTalesColors.inkStrong,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _deckChip(Map<String, dynamic> card) {
    final selected = _selected == '${card['id']}';
    return InkWell(
      onTap: () => _selectCard(card),
      borderRadius: BorderRadius.circular(QTalesRadius.md),
      child: Container(
        width: 158,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected ? QTalesColors.goldSoft : QTalesColors.card,
          borderRadius: BorderRadius.circular(QTalesRadius.md),
          border: Border.all(
            color: selected ? QTalesColors.goldDeep : QTalesColors.border,
            width: selected ? 2 : 1.2,
          ),
          boxShadow: selected ? QTalesShadow.pressed : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(QTalesRadius.sm),
              child: SizedBox(
                height: 72,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    EnvironmentIllustration(
                      environment: '${card['illustration'] ?? 'church'}',
                      height: 72,
                      radius: 0,
                    ),
                    // Story-aligned, distinct event overlay (original procedural art;
                    // does not reveal sequence numbering).
                    IgnorePointer(
                      child: CustomPaint(
                        painter: _PictureEventPainter(
                          cardId: '${card['id'] ?? ''}',
                          label: '${card['label'] ?? ''}',
                          text: '${card['text'] ?? ''}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${card['text']}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: QTalesType.caption.copyWith(
                color: QTalesColors.inkStrong,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Distinct, story-accurate event overlays for Session 3 Picture Ordering.
/// Based on authored card descriptions (A-D); does not change story content/order.
class _PictureEventPainter extends CustomPainter {
  final String cardId;
  final String label;
  final String text;
  _PictureEventPainter({
    required this.cardId,
    required this.label,
    required this.text,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // soft readability scrim at bottom
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.55, w, h * 0.45),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.18)],
        ).createShader(Rect.fromLTWH(0, h * 0.55, w, h * 0.45)),
    );
    final id = cardId.toLowerCase();
    if (id.contains('pic_a') || label == 'A') {
      _arrive(canvas, w, h);
    } else if (id.contains('pic_b') || label == 'B') {
      _quietReminder(canvas, w, h);
    } else if (id.contains('pic_c') || label == 'C') {
      _helpVisitor(canvas, w, h);
    } else if (id.contains('pic_d') || label == 'D') {
      _thankful(canvas, w, h);
    } else {
      _arrive(canvas, w, h);
    }
  }

  void _figure(
    Canvas c,
    Offset at,
    double s,
    Color shirt, {
    bool small = false,
    bool elder = false,
    bool wave = false,
    bool shh = false,
    bool seated = false,
  }) {
    final headR = s * (small ? 0.14 : 0.16) * (elder ? 0.95 : 1);
    final headY = seated ? at.dy - s * 0.08 : at.dy - s * 0.34;
    c.drawCircle(
      Offset(at.dx, headY),
      headR,
      Paint()..color = const Color(0xFFF1C27D),
    );
    // hair
    c.drawArc(
      Rect.fromCircle(
        center: Offset(at.dx, headY - headR * 0.15),
        radius: headR,
      ),
      pi,
      pi,
      false,
      Paint()
        ..color = elder ? const Color(0xFF9E9E9E) : const Color(0xFF5D4037)
        ..style = PaintingStyle.stroke
        ..strokeWidth = headR * 0.55,
    );
    // body
    final bodyTop = headY + headR * 0.85;
    final bodyH = seated ? s * 0.18 : s * 0.28;
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(at.dx, bodyTop + bodyH / 2),
          width: s * 0.22,
          height: bodyH,
        ),
        Radius.circular(s * 0.06),
      ),
      Paint()..color = shirt,
    );
    if (elder) {
      // cane
      c.drawLine(
        Offset(at.dx + s * 0.14, bodyTop + s * 0.02),
        Offset(at.dx + s * 0.18, bodyTop + bodyH + s * 0.08),
        Paint()
          ..color = QTalesColors.barkDark
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
    if (wave) {
      c.drawLine(
        Offset(at.dx + s * 0.11, bodyTop + s * 0.06),
        Offset(at.dx + s * 0.22, bodyTop - s * 0.02),
        Paint()
          ..color = const Color(0xFFF1C27D)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
    if (shh) {
      c.drawLine(
        Offset(at.dx + s * 0.02, bodyTop + s * 0.02),
        Offset(at.dx + s * 0.02, headY + headR * 0.35),
        Paint()
          ..color = const Color(0xFFF1C27D)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
      c.drawCircle(
        Offset(at.dx + s * 0.09, headY + headR * 0.05),
        s * 0.04,
        Paint()
          ..color = QTalesColors.primarySoft
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    if (!seated) {
      c.drawLine(
        Offset(at.dx - s * 0.04, bodyTop + bodyH),
        Offset(at.dx - s * 0.07, bodyTop + bodyH + s * 0.14),
        Paint()
          ..color = QTalesColors.inkStrong
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
      c.drawLine(
        Offset(at.dx + s * 0.04, bodyTop + bodyH),
        Offset(at.dx + s * 0.07, bodyTop + bodyH + s * 0.14),
        Paint()
          ..color = QTalesColors.inkStrong
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _arrive(Canvas c, double w, double h) {
    // path cue + 3 children arriving together
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.05, h * 0.78, w * 0.55, h * 0.12),
        const Radius.circular(6),
      ),
      Paint()..color = QTalesColors.gold.withValues(alpha: 0.35),
    );
    final base = h * 0.82;
    final s = h * 0.9;
    _figure(c, Offset(w * 0.18, base), s, QTalesColors.primary);
    _figure(c, Offset(w * 0.34, base), s, QTalesColors.secondary);
    _figure(c, Offset(w * 0.50, base), s, QTalesColors.teal);
    // door highlight
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.62, h * 0.46, w * 0.1, h * 0.3),
        const Radius.circular(3),
      ),
      Paint()..color = QTalesColors.goldSoft.withValues(alpha: 0.45),
    );
  }

  void _quietReminder(Canvas c, double w, double h) {
    final base = h * 0.84;
    final s = h * 0.88;
    _figure(
      c,
      Offset(w * 0.28, base),
      s,
      QTalesColors.coral,
      shh: true,
    ); // Sweet reminding
    _figure(
      c,
      Offset(w * 0.52, base),
      s * 0.95,
      QTalesColors.primary,
      small: true,
    );
    _figure(
      c,
      Offset(w * 0.68, base),
      s * 0.95,
      QTalesColors.secondary,
      small: true,
    );
    // quiet marks
    final tp = TextPainter(
      text: TextSpan(
        text: 'Shh…',
        style: TextStyle(
          color: QTalesColors.inkStrong,
          fontSize: h * 0.16,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(w * 0.12, h * 0.18));
  }

  void _helpVisitor(Canvas c, double w, double h) {
    // pew/seat cue
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.58, h * 0.62, w * 0.28, h * 0.1),
        const Radius.circular(3),
      ),
      Paint()..color = QTalesColors.bark.withValues(alpha: 0.55),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.6, h * 0.52, w * 0.24, h * 0.12),
        const Radius.circular(3),
      ),
      Paint()..color = QTalesColors.bark.withValues(alpha: 0.45),
    );
    final base = h * 0.82;
    final s = h * 0.88;
    _figure(c, Offset(w * 0.26, base), s, QTalesColors.teal); // Meldred guiding
    _figure(
      c,
      Offset(w * 0.46, base),
      s * 0.98,
      QTalesColors.primaryLight,
      elder: true,
    ); // older visitor
    // guiding arrow
    c.drawLine(
      Offset(w * 0.34, h * 0.52),
      Offset(w * 0.56, h * 0.52),
      Paint()
        ..color = QTalesColors.success
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    final ap = Path()
      ..moveTo(w * 0.56, h * 0.52)
      ..lineTo(w * 0.52, h * 0.48)
      ..lineTo(w * 0.52, h * 0.56)
      ..close();
    c.drawPath(ap, Paint()..color = QTalesColors.success);
  }

  void _thankful(Canvas c, double w, double h) {
    final base = h * 0.84;
    final s = h * 0.86;
    _figure(
      c,
      Offset(w * 0.3, base),
      s * 0.96,
      QTalesColors.primaryLight,
      elder: true,
      wave: true,
    );
    _figure(
      c,
      Offset(w * 0.54, base),
      s * 0.92,
      QTalesColors.primary,
      small: true,
    );
    _figure(
      c,
      Offset(w * 0.7, base),
      s * 0.92,
      QTalesColors.secondary,
      small: true,
    );
    // thank you / heart cue
    c.drawCircle(
      Offset(w * 0.42, h * 0.26),
      h * 0.11,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
    final heart = Path();
    final hx = w * 0.42, hy = h * 0.27, hs = h * 0.055;
    heart.moveTo(hx, hy + hs * 0.3);
    heart.cubicTo(
      hx - hs,
      hy - hs * 0.2,
      hx - hs * 1.2,
      hy + hs * 0.8,
      hx,
      hy + hs * 1.2,
    );
    heart.cubicTo(
      hx + hs * 1.2,
      hy + hs * 0.8,
      hx + hs,
      hy - hs * 0.2,
      hx,
      hy + hs * 0.3,
    );
    c.drawPath(heart, Paint()..color = QTalesColors.coral);
  }

  @override
  bool shouldRepaint(covariant _PictureEventPainter old) =>
      old.cardId != cardId || old.label != label || old.text != text;
}
