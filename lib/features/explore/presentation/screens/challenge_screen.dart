import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/back_app_bar.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../../core/widgets/plate.dart';
import '../../../scan/domain/label_analyser.dart';
import '../../../scan/domain/verdict.dart';
import '../../../scan/presentation/verdict_style.dart';

/// Predict → reveal → reframe. A short quiz that confronts the guesses people
/// make about ingredients. The best score is saved to the profile.
class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key});

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

enum _Guess { gluten, check, fine }

class _ChallengeScreenState extends State<ChallengeScreen> {
  static final _questions = [
    'Maltodextrin',
    'Barley malt extract',
    'Modified starch',
    'Caramel colour',
    'Compounded asafoetida',
    'Ragi flour',
    'Sooji',
    'Glucose syrup',
  ].map(classify).toList();

  int _index = 0;
  _Guess? _guess;
  int _correct = 0;

  _Guess _answerFor(Verdict v) => switch (v) {
        Verdict.contains => _Guess.gluten,
        Verdict.hidden || Verdict.cross => _Guess.check,
        _ => _Guess.fine,
      };

  void _pick(_Guess g) {
    if (_guess != null) return;
    setState(() {
      _guess = g;
      if (g == _answerFor(_questions[_index].verdict)) _correct++;
    });
  }

  void _next() {
    setState(() {
      _index++;
      _guess = null;
    });
    if (_index >= _questions.length) {
      context.read<SessionController>().recordChallengeScore(_correct).catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _index >= _questions.length;
    return AppScaffold(
      appBar: const BackAppBar(title: 'Label challenge'),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
          child: done ? _summary(context) : _question(context),
        ),
      ),
    );
  }

  Widget _question(BuildContext context) {
    final q = _questions[_index];
    final answer = _answerFor(q.verdict);
    final revealed = _guess != null;
    final v = q.verdict == Verdict.notFlagged ? Verdict.usuallyFine : q.verdict;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (_index + (revealed ? 1 : 0)) / _questions.length,
            minHeight: 6,
            color: AppColors.primary,
            backgroundColor: AppColors.border,
          ),
        ),
        const SizedBox(height: 8),
        Text('${_index + 1} of ${_questions.length}', style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
        const SizedBox(height: 18),
        MarkedLine(lead: 'Does this contain ', marked: 'gluten?', style: AppTheme.display(size: 24, weight: FontWeight.w800)),
        const SizedBox(height: 18),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                  decoration: BoxDecoration(
                    color: revealed ? v.background : AppColors.surface,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: revealed ? v.color : AppColors.border, width: 1.4),
                  ),
                  child: Column(
                    children: [
                      Plate(emoji: revealed ? v.emoji : '❓', tint: revealed ? v.background : const Color(0xFFEFE6CF), size: 90),
                      const SizedBox(height: 14),
                      Text(q.text, textAlign: TextAlign.center, style: AppTheme.display(size: 26, weight: FontWeight.w800)),
                      if (revealed) ...[
                        const SizedBox(height: 10),
                        Text(q.verdict == Verdict.notFlagged ? 'Naturally gluten-free' : v.label,
                            style: TextStyle(color: v.color, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text(q.displayReason, textAlign: TextAlign.center, style: const TextStyle(height: 1.4, color: AppColors.ink)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                for (final (g, label) in [
                  (_Guess.gluten, 'Yes – it has gluten'),
                  (_Guess.check, 'Maybe – depends on source'),
                  (_Guess.fine, 'No – it’s fine'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _GuessButton(
                      label: label,
                      state: !revealed
                          ? _GuessState.idle
                          : g == answer
                              ? _GuessState.right
                              : g == _guess
                                  ? _GuessState.wrong
                                  : _GuessState.dim,
                      onTap: () => _pick(g),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (revealed) LeafButton(label: _index == _questions.length - 1 ? 'See my result' : 'Next', icon: Icons.arrow_forward_rounded, onPressed: _next),
      ],
    );
  }

  Widget _summary(BuildContext context) {
    final best = context.watch<SessionController>().profile?.challengeBest ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        const Center(child: Plate(emoji: '🏆', tint: Color(0xFFF2DE9C), size: 120)),
        const SizedBox(height: 16),
        Center(child: MarkerText('$_correct / ${_questions.length}', style: AppTheme.display(size: 46, weight: FontWeight.w800))),
        const SizedBox(height: 4),
        Text('Your best: ${best > _correct ? best : _correct}', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.inkSoft)),
        const SizedBox(height: 18),
        Text(
          'Names mislead us. “Malt” in maltodextrin is harmless, while gluten hides in “modified starch” and hing.\n\n'
          'The same is true of taste: in a blind test, 74% of people preferred gluten-free cake on texture – but only once they couldn’t see it.',
          textAlign: TextAlign.center,
          style: AppTheme.display(size: 15, weight: FontWeight.w400).copyWith(height: 1.5),
        ),
        const Spacer(),
        LeafButton(
          label: 'Play again',
          icon: Icons.refresh_rounded,
          onPressed: () => setState(() {
            _index = 0;
            _correct = 0;
            _guess = null;
          }),
        ),
        const SizedBox(height: 10),
        LeafButton(label: 'Done', outlined: true, onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}

enum _GuessState { idle, right, wrong, dim }

class _GuessButton extends StatelessWidget {
  const _GuessButton({required this.label, required this.state, required this.onTap});
  final String label;
  final _GuessState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (state) {
      _GuessState.idle => (AppColors.surface, AppColors.ink, null),
      _GuessState.right => (AppColors.safeBg, AppColors.safe, Icons.check_circle_rounded),
      _GuessState.wrong => (AppColors.dangerBg, AppColors.danger, Icons.cancel_rounded),
      _GuessState.dim => (AppColors.surface, AppColors.inkFaint, null),
    };
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: AppShapes.leaf(20),
        side: BorderSide(color: state == _GuessState.idle ? AppColors.ink.withValues(alpha: 0.6) : bg),
      ),
      child: InkWell(
        borderRadius: AppShapes.leaf(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Expanded(child: Text(label, style: AppTheme.display(size: 15, weight: FontWeight.w600, color: fg))),
              if (icon != null) Icon(icon, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}
