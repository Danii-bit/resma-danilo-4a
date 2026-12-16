import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'services/content_service.dart';
import 'services/diagnostics_service.dart';
import 'services/music_service.dart';
import 'state/learning_state.dart';

/// Register the licence of every bundled font.
///
/// The SIL Open Font License requires the copyright notice and the licence
/// text to travel with the font, so they are bundled as assets and shown in
/// the app under Settings -> Licences.
void _registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    final notice = await rootBundle.loadString('assets/fonts/OFL-Baloo2.txt');
    yield LicenseEntryWithLineBreaks(['Baloo 2'], notice);
  });
  LicenseRegistry.addLicense(() async* {
    final notice = await rootBundle.loadString('assets/fonts/OFL-Nunito.txt');
    yield LicenseEntryWithLineBreaks(['Nunito'], notice);
  });
}

Future<void> main() async {
  // Stopwatch starts before anything else so startup means "launch to first
  // usable frame", which is what a teacher actually waits for.
  final sw = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  DiagnosticsService.instance.attach();
  MusicService.instance.attachLifecycle();
  _registerFontLicences();

  final content = await ContentService().loadStories();
  final state = LearningState();
  await state.init(content);

  runApp(QTalesApp(state: state));

  WidgetsBinding.instance.addPostFrameCallback((_) {
    sw.stop();
    DiagnosticsService.instance.recordStartup(sw.elapsed);
  });
}
