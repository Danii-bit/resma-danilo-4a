import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'save_service.dart';

/// Lightweight on-device performance instrumentation.
///
/// This exists because Phase 7 has to be measured, not assumed: without numbers
/// from a real phone, "the app is fast" is a guess. Everything here is opt-in
/// (the overlay is off by default), cheap (rolling counters, no per-frame
/// allocation) and local (nothing leaves the device).
class DiagnosticsService extends ChangeNotifier {
  DiagnosticsService._();

  static final DiagnosticsService instance = DiagnosticsService._();

  bool overlayVisible = false;

  Duration? startup;
  int _frameCount = 0;
  Duration _buildTotal = Duration.zero;
  Duration _rasterTotal = Duration.zero;
  Duration _worstBuild = Duration.zero;
  Duration _worstRaster = Duration.zero;
  Duration _worstFrame = Duration.zero;
  int _overBudgetFrames = 0;

  final List<Map<String, dynamic>> transitions = [];
  final Queue<String> _log = Queue<String>();

  void attach() {
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  void _onTimings(List<FrameTiming> timings) {
    if (timings.isEmpty) return;
    final latest = timings.last;
    final build = latest.buildDuration;
    final raster = latest.rasterDuration;
    final frame = build + raster;

    _frameCount++;
    _buildTotal += build;
    _rasterTotal += raster;
    if (build > _worstBuild) _worstBuild = build;
    if (raster > _worstRaster) _worstRaster = raster;
    if (frame > _worstFrame) _worstFrame = frame;
    // 16.7 ms is one frame at 60 Hz. Anything slower is a dropped frame.
    if (frame > const Duration(milliseconds: 17)) _overBudgetFrames++;

    if (overlayVisible) notifyListeners();
  }

  void recordStartup(Duration elapsed) {
    startup = elapsed;
    _log.add('startup ${elapsed.inMilliseconds} ms');
  }

  /// Called just before a screen change; the elapsed time is recorded once the
  /// next frame has actually been produced, which is what a child perceives.
  void markTransition(String name) {
    final started = DateTime.now();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final took = DateTime.now().difference(started);
      transitions.insert(0, {
        'name': name,
        'ms': took.inMilliseconds,
        'at': DateTime.now().toIso8601String(),
      });
      while (transitions.length > 40) {
        transitions.removeLast();
      }
      _log.add('$name ${took.inMilliseconds} ms');
      notifyListeners();
    });
  }

  double get averageBuildMs =>
      _frameCount == 0 ? 0 : _buildTotal.inMicroseconds / 1000 / _frameCount;
  double get averageRasterMs =>
      _frameCount == 0 ? 0 : _rasterTotal.inMicroseconds / 1000 / _frameCount;
  double get worstFrameMs => _worstFrame.inMicroseconds / 1000;
  int get frameCount => _frameCount;
  int get overBudgetFrames => _overBudgetFrames;

  Map<String, dynamic> snapshot() => {
    'startup_ms': startup?.inMilliseconds,
    'frames': _frameCount,
    'avg_build_ms': double.parse(averageBuildMs.toStringAsFixed(2)),
    'avg_raster_ms': double.parse(averageRasterMs.toStringAsFixed(2)),
    'worst_frame_ms': double.parse(worstFrameMs.toStringAsFixed(2)),
    'over_budget_frames': _overBudgetFrames,
    'transitions': transitions.take(10).toList(),
  };

  String get summary => [
    'startup: ${startup?.inMilliseconds ?? '-'} ms',
    'frames sampled: $_frameCount',
    'avg build: ${averageBuildMs.toStringAsFixed(2)} ms',
    'avg raster: ${averageRasterMs.toStringAsFixed(2)} ms',
    'worst frame: ${worstFrameMs.toStringAsFixed(2)} ms',
    'frames over 16.7 ms: $_overBudgetFrames',
    if (transitions.isNotEmpty)
      'last transitions: ${transitions.take(5).map((t) => '${t['name']} ${t['ms']}ms').join(', ')}',
  ].join('\n');

  /// Returns false where the platform has no real file system (the web build),
  /// where Copy is the honest way to get the numbers out.
  Future<bool> exportToFile() async {
    try {
      return await SaveService().exportText(
        'qtales_diagnostics.txt',
        snapshot().toString(),
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> copySummary() async {
    await Clipboard.setData(ClipboardData(text: summary));
  }

  void setOverlayVisible(bool value) {
    overlayVisible = value;
    notifyListeners();
  }

  void reset() {
    _frameCount = 0;
    _buildTotal = Duration.zero;
    _rasterTotal = Duration.zero;
    _worstBuild = Duration.zero;
    _worstRaster = Duration.zero;
    _worstFrame = Duration.zero;
    _overBudgetFrames = 0;
    transitions.clear();
    notifyListeners();
  }
}
