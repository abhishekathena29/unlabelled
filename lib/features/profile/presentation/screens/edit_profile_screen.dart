import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/back_app_bar.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../onboarding/presentation/widgets/preference_pickers.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late String _condition;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final s = context.read<SessionController>();
    _name = TextEditingController(text: s.displayName);
    _condition = s.profile?.condition ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<SessionController>().updateProfile(name: _name.text.trim(), condition: _condition);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) showAppSnack(context, 'Couldn’t save. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const BackAppBar(title: 'Edit profile'),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
                children: [
                  Form(
                    key: _form,
                    child: AppTextField(
                      label: 'Name',
                      controller: _name,
                      validator: Validators.name,
                      textCapitalization: TextCapitalization.words,
                    ),
                  ),
                  const SectionHeader(lead: 'Why are you ', marked: 'here?'),
                  ConditionPicker(selected: _condition, onSelected: (c) => setState(() => _condition = c)),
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
