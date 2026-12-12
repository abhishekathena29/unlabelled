import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/marker_text.dart';
import '../widgets/preference_pickers.dart';

/// Two quick steps after sign-up: who you are, then what to avoid. Saving
/// marks the profile as onboarded and the auth gate moves on to Home.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  final _nameForm = GlobalKey<FormState>();
  late final TextEditingController _name;
  int _step = 0;
  String _condition = 'Celiac disease';
  Set<String> _avoid = {'gluten'};
  List<String> _custom = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final session = context.read<SessionController>();
    _name = TextEditingController(text: session.displayName);
    final p = session.profile;
    if (p != null) {
      if (p.condition.isNotEmpty) _condition = p.condition;
      _avoid = {...p.avoid};
      _custom = [...p.customAvoid];
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    _name.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
    _pages.animateToPage(step, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  Future<void> _next() async {
    if (_step == 0) {
      if (!_nameForm.currentState!.validate()) return;
      _goTo(1);
      return;
    }
    if (_avoid.isEmpty && _custom.isEmpty) {
      showAppSnack(context, 'Pick at least one thing to look out for.');
      return;
    }
    setState(() => _saving = true);
    try {
      await context.read<SessionController>().completeOnboarding(
            name: _name.text.trim(),
            condition: _condition,
            avoid: _avoid,
            customAvoid: _custom,
          );
    } catch (e) {
      if (mounted) showAppSnack(context, 'Couldn’t save your preferences. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(0);
      },
      child: AppScaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Row(
                  children: [
                    if (_step > 0)
                      RoundIconButton(icon: Icons.chevron_left_rounded, onPressed: () => _goTo(0))
                    else
                      RoundIconButton(
                        icon: Icons.logout_rounded,
                        tooltip: 'Sign out',
                        onPressed: () => context.read<SessionController>().signOut(),
                      ),
                    const SizedBox(width: 16),
                    Expanded(child: _StepBar(step: _step, count: 2)),
                    const SizedBox(width: 16),
                    Text('${_step + 1}/2', style: AppTheme.display(size: 14, weight: FontWeight.w600)),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [_aboutYou(), _avoidList()],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: LeafButton(
                  label: _step == 0 ? 'Continue' : 'Start decoding',
                  icon: _step == 0 ? Icons.arrow_forward_rounded : Icons.check_rounded,
                  loading: _saving,
                  onPressed: _next,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _aboutYou() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      children: [
        Text('Tell us\nabout you', style: AppTheme.display(size: 34, weight: FontWeight.w800)),
        const SizedBox(height: 10),
        MarkedLine(
          lead: 'so every scan is ',
          marked: 'made for you',
          style: AppTheme.display(size: 16, weight: FontWeight.w500, color: AppColors.inkSoft),
        ),
        const SizedBox(height: 26),
        Form(
          key: _nameForm,
          child: AppTextField(
            label: 'What should we call you?',
            controller: _name,
            validator: Validators.name,
            textCapitalization: TextCapitalization.words,
          ),
        ),
        const SectionHeader(lead: 'Why are you ', marked: 'here?'),
        ConditionPicker(selected: _condition, onSelected: (c) => setState(() => _condition = c)),
      ],
    );
  }

  Widget _avoidList() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      children: [
        Text('What do you\nwant to avoid?', style: AppTheme.display(size: 34, weight: FontWeight.w800)),
        const SizedBox(height: 10),
        MarkedLine(
          lead: 'we’ll look out for these ',
          marked: 'in every scan',
          style: AppTheme.display(size: 16, weight: FontWeight.w500, color: AppColors.inkSoft),
        ),
        const SizedBox(height: 24),
        AllergenPicker(
          selected: _avoid,
          onToggle: (id) => setState(() => _avoid = _avoid.contains(id) ? ({..._avoid}..remove(id)) : {..._avoid, id}),
        ),
        if (!_avoid.contains('gluten'))
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text(
              'Unlabelled is built around gluten – keep it selected for the full decoder.',
              style: TextStyle(color: AppColors.warning, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        const SectionHeader(lead: 'Anything ', marked: 'else?'),
        CustomAvoidEditor(words: _custom, onChanged: (w) => setState(() => _custom = w)),
      ],
    );
  }
}

class _StepBar extends StatelessWidget {
  const _StepBar({required this.step, required this.count});
  final int step;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 6,
              margin: EdgeInsets.only(right: i == count - 1 ? 0 : 6),
              decoration: BoxDecoration(
                color: i <= step ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
      ],
    );
  }
}
