import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/feedback.dart';
import '../../data/auth_repository.dart';
import '../widgets/auth_layout.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});
  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.read<AuthRepository>().sendPasswordReset(_email.text);
      if (mounted) setState(() => _sent = true);
    } on AuthFailure catch (e) {
      if (mounted) showAppSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Reset your\npassword',
      subtitleLead: 'we’ll email you ',
      subtitleMarked: 'a reset link',
      emoji: '🍋',
      children: [
        if (_sent)
          CreamCard(
            color: AppColors.safeBg,
            child: Row(
              children: [
                const Icon(Icons.mark_email_read_rounded, color: AppColors.safe, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Check ${_email.text.trim()} for a link to reset your password. It may take a minute – and peek in spam too.',
                    style: const TextStyle(color: AppColors.ink, height: 1.4),
                  ),
                ),
              ],
            ),
          )
        else
          Form(
            key: _form,
            child: AppTextField(
              label: 'Email',
              controller: _email,
              hint: 'you@example.com',
              validator: Validators.email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
          ),
        const SizedBox(height: 28),
        if (_sent)
          LeafButton(label: 'Back to sign in', onPressed: () => Navigator.of(context).pop())
        else
          LeafButton(label: 'Send reset link', icon: Icons.send_rounded, loading: _busy, onPressed: _submit),
      ],
    );
  }
}
