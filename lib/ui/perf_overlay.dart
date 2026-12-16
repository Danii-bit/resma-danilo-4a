import 'package:flutter/material.dart';

import '../services/diagnostics_service.dart';

/// A small, opt-in frame-timing overlay.
///
/// It exists so Phase 7 can be measured on a real phone rather than guessed at.
/// It renders a single cheap widget and repaints only while it is visible.
class PerfOverlay extends StatelessWidget {
  const PerfOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final d = DiagnosticsService.instance;
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        if (!d.overlayVisible) return const SizedBox.shrink();
        return Positioned(
          left: 8,
          top: MediaQuery.of(context).padding.top + 8,
          child: IgnorePointer(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xCC000000),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DefaultTextStyle(
                style: const TextStyle(
                  color: Color(0xFF7CFC9A),
                  fontFamily: 'Nunito',
                  fontSize: 11,
                ),
                child: Text(
                  'build ${d.averageBuildMs.toStringAsFixed(1)}ms  '
                  'raster ${d.averageRasterMs.toStringAsFixed(1)}ms  '
                  'worst ${d.worstFrameMs.toStringAsFixed(1)}ms  '
                  'over ${d.overBudgetFrames}',
                  textDirection: TextDirection.ltr,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
