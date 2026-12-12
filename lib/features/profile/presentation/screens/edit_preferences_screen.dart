import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/back_app_bar.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../onboarding/presentation/widgets/preference_pickers.dart';

class EditPreferencesScreen extends StatefulWidget {
  const EditPreferencesScreen({super.key});

  @override
  State<EditPreferencesScreen> createState() => _EditPreferencesScreenState();
}

class _EditPreferencesScreenState extends State<EditPreferencesScreen> {
  late Set<String> _avoid;
  late List<String> _custom;
  late List<String> _customAllergens;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<SessionController>().profile;
    _avoid = {...?p?.avoid};
    _custom = [...?p?.customAvoid];
    _customAllergens = [...?p?.customAllergens];
  }

  Future<void> _save() async {
    if (_avoid.isEmpty && _custom.isEmpty && _customAllergens.isEmpty) {
      showAppSnack(context, 'Pick at least one thing to look out for.');
      return;
    }
    setState(() => _saving = true);
    try {
      await context.read<SessionController>().updateProfile(avoid: _avoid, customAvoid: _custom, customAllergens: _customAllergens);
      if (mounted) {
        showAppSnack(context, 'Saved. New scans will use your updated list.');
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) showAppSnack(context, 'Couldn’t save. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const BackAppBar(title: 'What you avoid'),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
                children: [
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
                  const SectionHeader(lead: 'Your own ', marked: 'allergens'),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text('Always flagged in red.', style: TextStyle(color: AppColors.inkSoft)),
                  ),
                  CustomAvoidEditor(
                    words: _customAllergens,
                    hint: 'Add an allergen, e.g. lupin',
                    onChanged: (w) => setState(() {
                      _customAllergens = w;
                      _custom = _custom.where((x) => !w.contains(x)).toList();
                    }),
                  ),
                  const SectionHeader(lead: 'Things you ', marked: 'avoid'),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text('Flagged as something to check.', style: TextStyle(color: AppColors.inkSoft)),
                  ),
                  CustomAvoidEditor(
                    words: _custom,
                    onChanged: (w) => setState(() {
                      _custom = w;
                      _customAllergens = _customAllergens.where((x) => !w.contains(x)).toList();
                    }),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 12),
              child: LeafButton(label: 'Save', icon: Icons.check_rounded, loading: _saving, onPressed: _save),
            ),
          ],
        ),
      ),
    );
  }
}
