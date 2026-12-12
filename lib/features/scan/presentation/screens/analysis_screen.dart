import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../../core/widgets/plate.dart';
import '../../../history/application/history_controller.dart';
import '../../domain/label_analyser.dart';
import '../../domain/product_kind.dart';
import '../../domain/scan_result.dart';
import 'result_screen.dart';

/// Short, honest "working" screen. The analysis itself is instant; the
/// stepped reveal gives people a moment to read what's being checked.
class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({
    super.key,
    required this.productName,
    required this.text,
    required this.kind,
    required this.source,
    this.save = true,
  });

  final String productName;
  final String text;
  final ProductKind kind;
  final ScanSource source;

  /// Whether to store the scan in the user's history.
  final bool save;

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> with SingleTickerProviderStateMixin {
  static const _steps = [
    'Reading ingredients',
    'Matching 40+ hidden gluten names',
    'Checking “may contain” warnings',
    'Looking for your allergens',
  ];

  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  Timer? _timer;
  int _done = 0;
  late final ScanResult _result;

  @override
  void initState() {
    super.initState();
    final profile = context.read<SessionController>().profile;
    final analysed = analyseLabel(
      productName: widget.productName,
      rawText: widget.text,
      selectedAllergens: {...?profile?.avoid},
      customAvoid: [...?profile?.customAvoid],
      customAllergens: [...?profile?.customAllergens],
      emoji: widget.kind.emoji,
      tint: widget.kind.tint.toARGB32(),
      source: widget.source,
    );
    _result = widget.save ? context.read<HistoryController>().save(analysed) : analysed;

    _timer = Timer.periodic(const Duration(milliseconds: 550), (t) {
      if (_done < _steps.length) {
        setState(() => _done++);
        return;
      }
      t.cancel();
      if (mounted) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ResultScreen(initial: _result)));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(),
              SizedBox(
                width: 240,
                height: 220,
                child: AnimatedBuilder(
                  animation: _spin,
                  builder: (context, child) => Stack(
                    alignment: Alignment.center,
                    children: [
                      child!,
                      Transform.translate(
                        offset: Offset(math.cos(_spin.value * 2 * math.pi) * 46, math.sin(_spin.value * 2 * math.pi) * 34),
                        child: Container(
                          width: 74,
                          height: 74,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.35),
                            border: Border.all(color: AppColors.primary, width: 6),
                          ),
                        ),
                      ),
                    ],
                  ),
                  child: Plate(emoji: widget.kind.emoji, tint: widget.kind.tint, size: 190),
                ),
              ),
              const SizedBox(height: 28),
              MarkedLine(
                lead: 'Decoding ',
                marked: 'your label',
                style: AppTheme.display(size: 28, weight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                widget.productName,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.inkSoft, fontSize: 15),
              ),
              const SizedBox(height: 30),
              for (var i = 0; i < _steps.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: i < _done
                            ? const Icon(Icons.check_circle_rounded, key: ValueKey('done'), color: AppColors.primary, size: 24)
                            : i == _done
                            ? const SizedBox(
                                key: ValueKey('busy'),
                                width: 24,
                                height: 24,
                                child: Padding(padding: EdgeInsets.all(3), child: CircularProgressIndicator(strokeWidth: 2.4)),
                              )
                            : const Icon(Icons.radio_button_unchecked_rounded, key: ValueKey('todo'), color: AppColors.border, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          _steps[i],
                          style: AppTheme.display(
                            size: 15,
                            weight: i <= _done ? FontWeight.w600 : FontWeight.w400,
                            color: i <= _done ? AppColors.ink : AppColors.inkFaint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              Text(
                '“Food labels shouldn’t be a puzzle.”',
                style: AppTheme.display(size: 14, weight: FontWeight.w400, color: AppColors.inkSoft).copyWith(fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
