/// Story artwork dispatch.
///
/// Four environments now have a dedicated, richer painted scene; every other
/// story keeps the existing environment painter so a thumbnail is always the
/// place that story actually happens, never a generic placeholder.
library;

import 'package:flutter/material.dart';

import '../illustration_view.dart';
import 'storybook_scenes.dart';

const _richScenes = <String, String>{
  'house': 'homestead',
  'old_house': 'homestead',
  'home': 'homestead',
  'homestead': 'homestead',
  'school': 'school',
  'classroom': 'school',
  'garden': 'garden',
  'island': 'island',
};

/// The painted scene key for an environment, or null when the environment is
/// better served by the original diorama painter.
String? richSceneFor(String environment) =>
    _richScenes[environment.toLowerCase().trim()];

/// One story's artwork at thumbnail or hero size.
class StoryArtView extends StatelessWidget {
  final String environment;
  final double height;
  final double? width;
  final double radius;

  const StoryArtView({
    super.key,
    required this.environment,
    this.height = 80,
    this.width,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final scene = richSceneFor(environment);
    if (scene != null) {
      return StorybookScene(
        scene: scene,
        height: height,
        width: width,
        radius: radius,
      );
    }
    return EnvironmentIllustration(
      environment: environment,
      height: height,
      width: width,
      radius: radius,
    );
  }
}

/// The painted scene for one ordering event, chosen from the event's words.
String eventSceneFor(String text, int index) {
  final t = text.toLowerCase();
  if (t.contains('sweep') || t.contains('broom') || t.contains('floor')) {
    return 'sweep';
  }
  if (t.contains('arrang') ||
      t.contains('tidy') ||
      t.contains('fold') ||
      t.contains('shelf') ||
      t.contains('organise') ||
      t.contains('organize')) {
    return 'tidy';
  }
  if (t.contains('trash') ||
      t.contains('throw') ||
      t.contains('bin') ||
      t.contains('garbage') ||
      t.contains('rubbish')) {
    return 'bin';
  }
  if (t.contains('clean') || t.contains('neat') || t.contains('swept')) {
    return 'clean';
  }
  if (t.contains('school') || t.contains('class') || t.contains('lesson')) {
    return 'school';
  }
  if (t.contains('garden') || t.contains('plant') || t.contains('water')) {
    return 'garden';
  }
  if (t.contains('mother') ||
      t.contains('mom') ||
      t.contains('family') ||
      t.contains('sister') ||
      t.contains('brother')) {
    return 'family';
  }
  const fallback = ['sweep', 'tidy', 'bin', 'clean', 'countryside'];
  return fallback[index % fallback.length];
}

/// The painted object that best matches an answer, so a choice is illustrated
/// with the thing it names rather than a generic icon.
String objectForText(String text) {
  final t = text.toLowerCase();
  const map = <String, String>{
    'broom': 'broom',
    'sweep': 'broom',
    'trash': 'bin',
    'bin': 'bin',
    'garbage': 'bin',
    'rubbish': 'bin',
    'frame': 'frame',
    'picture': 'frame',
    'photo': 'frame',
    'ball': 'ball',
    'play': 'ball',
    'plant': 'plant',
    'watering': 'wateringcan',
    'water': 'wateringcan',
    'bell': 'bell',
    'flag': 'flag',
    'pencil': 'pencil',
    'write': 'pencil',
    'plate': 'plate',
    'food': 'plate',
    'shirt': 'shirt',
    'clothes': 'shirt',
    'bag': 'bag',
    'basket': 'bag',
    'clock': 'clock',
    "o'clock": 'clock',
    'time': 'clock',
    'house': 'house',
    'home': 'house',
    'school': 'school',
    'book': 'books',
    'story': 'books',
    'read': 'books',
    'sun': 'sun',
    'tree': 'tree',
    'flower': 'flower',
    'garden': 'flower',
    'window': 'window',
    'star': 'star',
    'heart': 'heart',
    'mother': 'heart',
    'family': 'heart',
    'magnifier': 'magnifier',
    'puzzle': 'puzzle',
    'game': 'controller',
    'trophy': 'trophy',
    'bell ': 'bell',
  };
  for (final entry in map.entries) {
    if (t.contains(entry.key)) return entry.value;
  }
  return 'books';
}
