import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/marker_text.dart';
import '../data/groq_label_reader.dart';
import '../data/label_capture_service.dart';
import '../data/sample_labels.dart';
import '../domain/scan_result.dart';
import '../presentation/screens/label_review_screen.dart';

/// Entry point for every scan: shows the source picker, runs capture + OCR
/// where needed, then opens the review screen.
Future<void> startScan(BuildContext context) async {
  final source = await showModalBottomSheet<ScanSource>(context: context, builder: (_) => const _ScanSourceSheet());
  if (source == null || !context.mounted) return;
  await openScanSource(context, source);
}

Future<void> openScanSource(BuildContext context, ScanSource source) async {
  final navigator = Navigator.of(context);
  switch (source) {
    case ScanSource.paste:
      navigator.push(MaterialPageRoute(builder: (_) => const LabelReviewScreen(source: ScanSource.paste)));
    case ScanSource.sample:
      final sample = await showModalBottomSheet<SampleLabel>(context: context, builder: (_) => const _SampleSheet());
      if (sample == null) return;
      navigator.push(
        MaterialPageRoute(
          builder: (_) =>
              LabelReviewScreen(source: ScanSource.sample, initialName: sample.name, initialText: sample.text, initialKind: sample.kind),
        ),
      );
    case ScanSource.camera || ScanSource.gallery:
      final service = context.read<LabelCaptureService>();
      if (!service.isSupported) {
        showAppSnack(context, 'Photo scanning works on Android and iOS. Paste the ingredients instead.');
        return;
      }
      if (!service.isConfigured) {
        showAppSnack(context, 'Photo scanning isn’t set up yet (missing Groq API key). Paste the ingredients instead.');
        return;
      }
      try {
        final file = await service.pick(camera: source == ScanSource.camera);
        if (file == null || !context.mounted) return;
        final captured = await withProgress(context, 'Reading the label…', () => service.read(file));
        if (!context.mounted) return;
        if (!captured.reading.isLabel || captured.ingredients.trim().isEmpty) {
          showAppSnack(context, 'We couldn’t find an ingredients list. Try again in better light, or type it in.');
        }
        navigator.push(
          MaterialPageRoute(
            builder: (_) => LabelReviewScreen(
              source: source,
              initialName: captured.productName,
              initialText: captured.ingredients,
              imagePath: captured.imagePath,
            ),
          ),
        );
      } on LabelReadException catch (e) {
        if (context.mounted) showAppSnack(context, e.message);
      } on PlatformException catch (e) {
        if (!context.mounted) return;
        showAppSnack(
          context,
          e.code.contains('access_denied') || e.code.contains('denied')
              ? 'Camera or photo access is off. You can turn it on in Settings.'
              : 'Couldn’t open the ${source == ScanSource.camera ? 'camera' : 'gallery'}.',
        );
      } catch (e) {
        if (context.mounted) showAppSnack(context, 'Couldn’t read that photo. Please try again.');
      }
  }
}

class _ScanSourceSheet extends StatelessWidget {
  const _ScanSourceSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MarkedLine(
              lead: 'Decode a ',
              marked: 'label',
              style: AppTheme.display(size: 24, weight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text('Point at the ingredients list – we’ll do the rest.', style: TextStyle(color: AppColors.inkSoft)),
            const SizedBox(height: 18),
            const _SourceTile(
              source: ScanSource.camera,
              icon: Icons.photo_camera_outlined,
              title: 'Take a photo',
              subtitle: 'Snap the ingredients on the pack',
            ),
            const _SourceTile(
              source: ScanSource.gallery,
              icon: Icons.photo_library_outlined,
              title: 'Choose from gallery',
              subtitle: 'Use a photo you already took',
            ),
            const _SourceTile(
              source: ScanSource.paste,
              icon: Icons.edit_note_rounded,
              title: 'Paste or type',
              subtitle: 'Copy from a shopping site',
            ),
            const _SourceTile(
              source: ScanSource.sample,
              icon: Icons.auto_awesome_outlined,
              title: 'Try a sample label',
              subtitle: 'See how decoding works',
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({required this.source, required this.icon, required this.title, required this.subtitle});

  final ScanSource source;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: AppShapes.leaf(22),
        child: InkWell(
          borderRadius: AppShapes.leaf(22),
          onTap: () => Navigator.pop(context, source),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTheme.display(size: 16, weight: FontWeight.w700)),
                      Text(subtitle, style: const TextStyle(fontSize: 13, color: AppColors.inkSoft)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.inkSoft),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SampleSheet extends StatelessWidget {
  const _SampleSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MarkedLine(
              lead: 'Pick a ',
              marked: 'sample',
              style: AppTheme.display(size: 22, weight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            for (final s in sampleLabels)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Text(s.kind.emoji, style: const TextStyle(fontSize: 28)),
                title: Text(s.name, style: AppTheme.display(size: 15.5, weight: FontWeight.w600)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(context, s),
              ),
          ],
        ),
      ),
    );
  }
}
