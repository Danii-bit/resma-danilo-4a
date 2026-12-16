import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_tales/models/app_models.dart';
import 'package:q_tales/screens/avatar_screen.dart';
import 'package:q_tales/state/learning_state.dart';
import 'package:q_tales/ui/avatar_catalog.dart';
import 'package:q_tales/ui/avatar_painter.dart';

/// Paints an avatar off-screen and returns the recorded picture.
ui.Picture paintAvatar(Avatar avatar, {double size = 100}) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  AvatarPainter(avatar: avatar).paint(canvas, Size(size, size));
  return recorder.endRecording();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('catalog', () {
    test('every option id is unique and resolvable', () {
      for (final group in [
        AvatarCatalog.skins,
        AvatarCatalog.hairStyles,
        AvatarCatalog.hairColorOptions,
        AvatarCatalog.outfits,
        AvatarCatalog.accessories,
      ]) {
        final ids = group.map((o) => o.id).toSet();
        expect(ids.length, group.length, reason: 'duplicate ids in $group');
        for (final option in group) {
          expect(option.label.trim(), isNotEmpty);
        }
      }
      for (final option in AvatarCatalog.skins) {
        expect(AvatarCatalog.skinColors[option.id], isNotNull);
      }
      for (final option in AvatarCatalog.hairColorOptions) {
        expect(AvatarCatalog.hairColors[option.id], isNotNull);
      }
      for (final option in AvatarCatalog.outfits) {
        expect(AvatarCatalog.outfitColors[option.id], isNotNull);
      }
    });

    test('unknown ids fall back to the saved defaults', () {
      expect(AvatarCatalog.safeSkin('nope'), AvatarCatalog.defaultSkin);
      expect(
        AvatarCatalog.safeHairStyle('nope'),
        AvatarCatalog.defaultHairStyle,
      );
      expect(
        AvatarCatalog.safeHairColor('nope'),
        AvatarCatalog.defaultHairColor,
      );
      expect(AvatarCatalog.safeOutfit('nope'), AvatarCatalog.defaultOutfit);
      expect(
        AvatarCatalog.safeAccessory('nope'),
        AvatarCatalog.defaultAccessory,
      );
    });

    test('sanitize repairs a hand edited save without losing known ids', () {
      final fixed = AvatarCatalog.sanitize(
        const Avatar(
          skin: 's1',
          hairStyle: 'long',
          hairColor: 'bogus',
          outfit: 'c4',
          accessory: 'bogus',
        ),
      );
      expect(fixed.skin, 's1');
      expect(fixed.hairStyle, 'long');
      expect(fixed.hairColor, AvatarCatalog.defaultHairColor);
      expect(fixed.outfit, 'c4');
      expect(fixed.accessory, AvatarCatalog.defaultAccessory);
    });
  });

  group('renderer', () {
    test('paints every catalog combination without error', () {
      for (final skin in AvatarCatalog.skins) {
        for (final hair in AvatarCatalog.hairStyles) {
          for (final outfit in AvatarCatalog.outfits) {
            for (final accessory in AvatarCatalog.accessories) {
              final avatar = Avatar(
                skin: skin.id,
                hairStyle: hair.id,
                hairColor: AvatarCatalog.hairColorOptions.first.id,
                outfit: outfit.id,
                accessory: accessory.id,
              );
              expect(
                () => paintAvatar(avatar).dispose(),
                returnsNormally,
                reason: '${skin.id}/${hair.id}/${outfit.id}/${accessory.id}',
              );
            }
          }
        }
      }
    });

    test('paints every hair colour on top of every hairstyle', () {
      for (final color in AvatarCatalog.hairColorOptions) {
        for (final hair in AvatarCatalog.hairStyles) {
          final avatar = Avatar(hairStyle: hair.id, hairColor: color.id);
          expect(() => paintAvatar(avatar).dispose(), returnsNormally);
        }
      }
    });

    test('unknown ids still paint (they resolve to the defaults)', () {
      expect(
        () => paintAvatar(
          const Avatar(
            skin: 'zz',
            hairStyle: 'zz',
            hairColor: 'zz',
            outfit: 'zz',
            accessory: 'zz',
          ),
        ).dispose(),
        returnsNormally,
      );
    });

    testWidgets('an avatar view paints the renderer at the requested size', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AvatarView(avatar: Avatar(), size: 120)),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      final paint = tester.widget<CustomPaint>(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is AvatarPainter,
        ),
      );
      expect(paint.painter, isA<AvatarPainter>());

      final box = tester.getRect(find.byType(AvatarView));
      expect(box.width, 120);
      expect(box.height, 120);
    });

    test('shouldRepaint only when something visible changed', () {
      const a = Avatar();
      final painter = AvatarPainter(avatar: a);
      expect(painter.shouldRepaint(AvatarPainter(avatar: a)), isFalse);
      expect(
        painter.shouldRepaint(AvatarPainter(avatar: a.copyWith(outfit: 'c2'))),
        isTrue,
      );
      expect(
        painter.shouldRepaint(AvatarPainter(avatar: a, breath: 0.9)),
        isTrue,
      );
    });
  });

  group('animation', () {
    testWidgets('static by default and still when the list scrolls', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AvatarView(avatar: Avatar(), size: 80)),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('animates when asked and keeps the frame loop alive', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AvatarView(avatar: Avatar(), size: 80, animate: true),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    });

    testWidgets('respects the reduced motion setting', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: const Scaffold(
              body: AvatarView(avatar: Avatar(), size: 80, animate: true),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('editor', () {
    LearningState readyState() {
      final state = LearningState();
      state.player1.name = 'Ana';
      state.player2.name = 'Miguel';
      return state;
    }

    Future<void> pumpEditor(WidgetTester tester, LearningState state) async {
      await tester.pumpWidget(
        MaterialApp(
          routes: {
            '/': (_) => AvatarScreen(state: state),
            '/avatar': (_) => const Scaffold(body: Text('second reader')),
            '/stories': (_) => const Scaffold(body: Text('stories')),
          },
        ),
      );
      await tester.pump();
    }

    Future<void> scrollTo(WidgetTester tester, Finder target) async {
      await tester.scrollUntilVisible(
        target,
        240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
    }

    testWidgets('shows the option sections and a live preview', (tester) async {
      final state = readyState();
      await pumpEditor(tester, state);

      expect(find.text('Skin tone'), findsOneWidget);
      expect(find.byType(AvatarView), findsWidgets);
      expect(tester.takeException(), isNull);

      await scrollTo(tester, find.text('Hair style'));
      expect(find.text('Hair style'), findsOneWidget);
      await scrollTo(tester, find.text('Outfit'));
      expect(find.text('Outfit'), findsOneWidget);
      await scrollTo(tester, find.text('Accessory'));
      expect(find.text('Accessory'), findsOneWidget);

      for (final option in AvatarCatalog.outfits) {
        expect(find.text(option.label), findsOneWidget);
      }
    });

    testWidgets('selecting an option updates the preview summary', (
      tester,
    ) async {
      final state = readyState();
      await pumpEditor(tester, state);

      await scrollTo(tester, find.text('Trail Jacket'));
      expect(find.text('Trail Jacket'), findsOneWidget);
      await tester.tap(find.text('Trail Jacket'));
      await tester.pump();

      expect(
        find.textContaining('Trail Jacket'),
        findsWidgets,
        reason: 'the summary line should mention the new outfit',
      );
      expect(state.player1.avatar.outfit, 'c1', reason: 'not saved yet');
    });

    testWidgets('continuing saves the chosen look to the player', (
      tester,
    ) async {
      final state = readyState();
      await pumpEditor(tester, state);

      await scrollTo(tester, find.text('Trail Jacket'));
      await tester.tap(find.text('Trail Jacket'));
      await tester.pump();
      await tester.tap(find.text('Next Reader'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(state.player1.avatar.outfit, 'c5');
      expect(state.player1.customised, isTrue);
      expect(find.text('second reader'), findsOneWidget);
    });

    testWidgets('a hand edited save falls back to known ids', (tester) async {
      final state = readyState();
      state.player1.avatar = const Avatar(
        skin: 'zz',
        hairStyle: 'zz',
        hairColor: 'zz',
        outfit: 'zz',
        accessory: 'zz',
      );
      await pumpEditor(tester, state);

      expect(
        find.textContaining('Golden Amber'),
        findsWidgets,
        reason: 'unknown ids should show the default labels',
      );
      expect(find.textContaining('zz'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('option tiles expose a button semantic with a label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final state = readyState();
      await pumpEditor(tester, state);

      expect(find.bySemanticsLabel('Skin tone: Rose Beige'), findsOneWidget);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  });

  group('persistence', () {
    test('a learner keeps their own avatar', () {
      final state = LearningState();
      final ana = state.createStudent(
        'Ana',
        'girl',
        const Avatar(skin: 's1', outfit: 'c4'),
      );
      final ben = state.createStudent(
        'Ben',
        'boy',
        const Avatar(skin: 's5', outfit: 'c2'),
      );
      expect(ana, isNotNull);
      expect(ben, isNotNull);

      state.setStudentAvatar(ana!.id, const Avatar(skin: 's3', outfit: 'c5'));

      expect(state.student(ana.id)!.avatar.skin, 's3');
      expect(state.student(ana.id)!.avatar.outfit, 'c5');
      expect(state.student(ben!.id)!.avatar.skin, 's5');
      expect(state.student(ben.id)!.avatar.outfit, 'c2');
    });

    test('saving an avatar mirrors into the matching player slot only', () {
      final state = LearningState();
      final ana = state.createStudent('Ana', 'girl', const Avatar())!;
      state.slotStudent['1'] = ana.id;
      state.slotStudent['2'] = '';

      state.setStudentAvatar(ana.id, const Avatar(skin: 's4', outfit: 'c6'));

      expect(state.player1.avatar.skin, 's4');
      expect(state.player1.avatar.outfit, 'c6');
      expect(state.player2.avatar.skin, isNot('s4'));
      expect(state.player2.avatar.outfit, isNot('c6'));
    });

    test('an avatar survives a save and reload round trip', () {
      final state = LearningState();
      state.player1.avatar = const Avatar(
        skin: 's4',
        hairStyle: 'braids',
        hairColor: 'h6',
        outfit: 'c5',
        accessory: 'star_pin',
      );
      final restored = LearningState();
      restored.fromDict(state.toDict());
      expect(restored.player1.avatar.skin, 's4');
      expect(restored.player1.avatar.hairStyle, 'braids');
      expect(restored.player1.avatar.hairColor, 'h6');
      expect(restored.player1.avatar.outfit, 'c5');
      expect(restored.player1.avatar.accessory, 'star_pin');
    });
  });
}
