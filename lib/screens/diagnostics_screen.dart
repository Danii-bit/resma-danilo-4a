import 'package:flutter/material.dart';

import '../services/diagnostics_service.dart';
import '../ui/design/q_tales_tokens.dart';
import '../ui/design/storybook_widgets.dart';

/// Measurements for teachers and developers.
///
/// The numbers come from this device only: nothing is uploaded and nothing is
/// recorded about the learner.
class DiagnosticsScreen extends StatelessWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final d = DiagnosticsService.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Diagnostics')),
      body: ListenableBuilder(
        listenable: d,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(QTalesSpace.lg),
          children: [
            StorybookCard(
              color: QTalesColors.goldSoft.withValues(alpha: 0.55),
              borderColor: QTalesColors.gold.withValues(alpha: 0.55),
              ornament: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: QTalesColors.goldDeep),
                  const SizedBox(width: QTalesSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'For teachers and developers',
                          style: QTalesType.titleSmall.copyWith(
                            color: QTalesColors.inkStrong,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'These numbers come from this device only. Nothing is '
                          'uploaded and nothing is recorded about the learner.',
                          style: QTalesType.caption.copyWith(
                            color: QTalesColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: QTalesSpace.md),
            StorybookCard(
              padding: const EdgeInsets.symmetric(
                horizontal: QTalesSpace.md,
                vertical: QTalesSpace.xs,
              ),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Show frame overlay',
                  style: QTalesType.titleSmall.copyWith(
                    color: QTalesColors.inkStrong,
                  ),
                ),
                subtitle: Text(
                  'A small live readout in the corner while you use the app',
                  style: QTalesType.caption.copyWith(
                    color: QTalesColors.inkMuted,
                  ),
                ),
                value: d.overlayVisible,
                onChanged: d.setOverlayVisible,
              ),
            ),
            const SizedBox(height: QTalesSpace.xl),
            const StorybookSectionHeader(title: 'Measurements'),
            const SizedBox(height: QTalesSpace.sm),
            StorybookCard(
              child: SelectableText(
                d.summary,
                style: QTalesType.caption.copyWith(
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                  height: 1.5,
                  color: QTalesColors.inkStrong,
                ),
              ),
            ),
            const SizedBox(height: QTalesSpace.md),
            Wrap(
              spacing: QTalesSpace.sm,
              runSpacing: QTalesSpace.sm,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    await d.copySummary();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Copied to clipboard'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final saved = await d.exportToFile();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          content: Text(
                            saved
                                ? 'Saved with the app data'
                                : 'No filesystem here - use Copy instead',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.save_alt_rounded, size: 18),
                  label: const Text('Save file'),
                ),
                OutlinedButton.icon(
                  onPressed: d.reset,
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: const Text('Reset counters'),
                ),
              ],
            ),
            const SizedBox(height: QTalesSpace.xl),
            const StorybookSectionHeader(title: 'How to read this'),
            const SizedBox(height: QTalesSpace.sm),
            StorybookCard(
              color: QTalesColors.cream,
              child: Text(
                '- build is the time spent creating widgets; raster is the time '
                'spent drawing them.\n'
                '- At 60 frames per second each frame has about 16.7 ms of '
                'budget.\n'
                '- "over" counts the frames that went past that budget. A few '
                'during a scene change are normal; a steady climb while reading '
                'is not.\n'
                '- Startup is measured from launching the app to the first '
                'rendered frame.\n\n'
                'Compare like with like: same device, same build type, same '
                'screens.',
                style: QTalesType.bodySmall.copyWith(
                  color: QTalesColors.inkSoft,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
