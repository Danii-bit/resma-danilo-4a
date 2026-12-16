import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/app_models.dart';

/// The content catalogue.
///
/// The eight learning sessions come first, in the order of the client's
/// session-flow document, and each one carries its own story, questions,
/// answer key, vocabulary and PLAY game. The extra practice story follows
/// them, so nothing that was built earlier is lost.
///
/// Every file is read from the app's own assets, so the whole journey works
/// with no internet connection.
class ContentService {
  /// The eight sessions, in order.
  static const List<String> _sessionFiles = [
    'session_01.json',
    'session_02.json',
    'session_03.json',
    'session_04.json',
    'session_05.json',
    'session_06.json',
    'session_07.json',
    'session_08.json',
  ];

  /// The stories that sit outside the eight-session sequence.
  static const List<String> _extraStoryFiles = [
    'story_09_whispering_river.json',
  ];

  /// The version of the content set. A save written before this version is
  /// migrated, so no learner ever loses their work when the curriculum
  /// changes.
  static const int contentVersion = 2;

  Future<List<StoryData>> loadStories() async {
    Future<StoryData> load(String path) async {
      final raw = await rootBundle.loadString(path);
      return StoryData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }

    // The nine content files are independent, so they are read concurrently
    // instead of one after another; the sort below keeps the same order.
    final out = await Future.wait([
      for (final f in _sessionFiles) load('assets/sessions/$f'),
      for (final f in _extraStoryFiles) load('assets/stories/$f'),
    ]);
    out.sort((a, b) => a.id.compareTo(b.id));
    return out;
  }

  /// What is still missing, session by session.
  ///
  /// The sessions whose story text and answer key have not been supplied are
  /// reported here, and in the app itself, rather than being filled in.
  static List<String> readinessNotes(List<StoryData> stories) {
    final out = <String>[];
    for (final s in stories.where((s) => s.isSession)) {
      if (s.isAwaitingSource) {
        out.add(
          'Session ${s.session} (${s.title}): waiting for the story passage, '
          'the comprehension questions and the answer key.',
        );
      }
    }
    return out;
  }
}
