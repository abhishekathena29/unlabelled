import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../profile/data/user_repository.dart';
import '../../data/auth_repository.dart';
import '../widgets/auth_layout.dart';
import 'sign_in_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final auth = context.read<AuthRepository>();
    final users = context.read<UserRepository>();
    try {
      final user = await auth.signUp(name: _name.text, email: _email.text, password: _password.text);
      await users.createIfMissing(user.uid, name: _name.text.trim(), email: user.email ?? _email.text.trim());
      // The auth gate takes over from here and shows onboarding.
    } on AuthFailure catch (e) {
      if (mounted) showAppSnack(context, e.message);
    } catch (e) {
      // Profile creation failed – onboarding will create it, so carry on.
      debugPrint('createIfMissing failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Create your\naccount',
      subtitleLead: 'and keep every scan ',
      subtitleMarked: 'in one place',
      emoji: '🥑',
      footer: AuthSwitchLink(
        prompt: 'Already have an account?',
        action: 'Sign in',
        onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SignInScreen())),
      ),
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              children: [
                AppTextField(
                  label: 'Your name',
                  controller: _name,
                  hint: 'Ann',
                  validator: Validators.name,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Email',
                  controller: _email,
                  hint: 'you@example.com',
                  validator: Validators.email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Password',
                  controller: _password,
                  hint: 'At least 6 characters',
                  obscure: true,
                  validator: Validators.password,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  onSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        LeafButton(label: 'Create account', icon: Icons.arrow_forward_rounded, loading: _busy, onPressed: _submit),
      ],
    );
  }
}
