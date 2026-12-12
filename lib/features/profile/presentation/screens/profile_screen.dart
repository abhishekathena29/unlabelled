import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../../core/widgets/pill_chip.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../history/application/history_controller.dart';
import '../../../scan/domain/allergen.dart';
import 'edit_preferences_screen.dart';
import 'edit_profile_screen.dart';

/// Profile tab: who you are, your stats, your avoid list and settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final history = context.watch<HistoryController>();
    final profile = session.profile;
    final name = session.displayName;
    void open(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 120),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.primary,
                child: Text(
                  initials(name),
                  style: AppTheme.display(size: 26, weight: FontWeight.w800, color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name.isEmpty ? 'Your profile' : name, style: AppTheme.display(size: 24, weight: FontWeight.w800)),
                    if ((profile?.condition ?? '').isNotEmpty)
                      MarkerText(profile!.condition, style: AppTheme.display(size: 14, weight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    Text(session.user?.email ?? '', style: const TextStyle(fontSize: 12.5, color: AppColors.inkFaint)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          CreamCard(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: StatRow(
              items: [
                StatItem(icon: Icons.document_scanner_outlined, label: '${history.scans.length}\nscanned'),
                StatItem(icon: Icons.error_outline_rounded, label: '${history.glutenFlagsFound}\nflags found', color: AppColors.danger),
                StatItem(icon: Icons.spa_outlined, label: '${history.falseAlarmsCalmed}\nfalse alarms', color: AppColors.calm),
                StatItem(icon: Icons.check_circle_outline_rounded, label: '${history.safeFinds}\nsafe finds', color: AppColors.safe),
              ],
            ),
          ),
          SectionHeader(
            lead: 'What you ',
            marked: 'avoid',
            trailing: TextButton(onPressed: () => open(const EditPreferencesScreen()), child: const Text('Edit')),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in profile?.avoid ?? const <String>{})
                PillChip(
                  label: '${allergenById(id)?.emoji ?? ''} ${avoidName(id)}',
                  selected: true,
                  onTap: () => open(const EditPreferencesScreen()),
                ),
              for (final w in profile?.customAllergens ?? const <String>[])
                PillChip(label: '⚠️ $w', selected: true, onTap: () => open(const EditPreferencesScreen())),
              for (final w in profile?.customAvoid ?? const <String>[])
                PillChip(label: w, onTap: () => open(const EditPreferencesScreen())),
            ],
          ),
          const SectionHeader(lead: 'App ', marked: 'settings'),
          CreamCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingTile(icon: Icons.person_outline_rounded, title: 'Edit profile', onTap: () => open(const EditProfileScreen())),
                const Divider(indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_none_rounded, color: AppColors.ink),
                  title: Text('Tips & reminders', style: AppTheme.display(size: 15, weight: FontWeight.w600)),
                  value: profile?.notifications ?? true,
                  onChanged: (v) => session.updateProfile(notifications: v),
                ),
                const Divider(indent: 16, endIndent: 16),
                _SettingTile(
                  icon: Icons.shield_outlined,
                  title: 'Privacy & about',
                  subtitle: 'Photos are read on your phone',
                  onTap: () => _showAbout(context),
                ),
                const Divider(indent: 16, endIndent: 16),
                _SettingTile(icon: Icons.logout_rounded, title: 'Sign out', onTap: () => _signOut(context)),
                const Divider(indent: 16, endIndent: 16),
                _SettingTile(
                  icon: Icons.delete_outline_rounded,
                  title: 'Delete account',
                  color: AppColors.danger,
                  onTap: () => _deleteAccount(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Disclaimer(),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final ok = await confirmDialog(context, title: 'Sign out?', message: 'Your scans stay safe in your account.', confirmLabel: 'Sign out');
    if (ok && context.mounted) await context.read<SessionController>().signOut();
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final password = await showDialog<String>(context: context, builder: (_) => const _DeleteAccountDialog());
    if (password == null || !context.mounted) return;
    final session = context.read<SessionController>();
    try {
      await withProgress(context, 'Deleting your account…', () => session.deleteAccount(password));
    } on AuthFailure catch (e) {
      if (context.mounted) showAppSnack(context, e.message);
    } catch (e) {
      if (context.mounted) showAppSnack(context, 'Couldn’t delete your account. Please try again.');
    }
  }

  void _showAbout(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MarkedLine(
                lead: 'About ',
                marked: 'Unlabelled',
                style: AppTheme.display(size: 22, weight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              const Text(
                'Unlabelled is an education and label-literacy tool. It is not a medical device and cannot guarantee a product is safe – false negatives are possible.\n\n'
                'Label photos are read on your device and never uploaded. Your profile, preferences and the text of your scans are stored in your account so you can see them on any device. You can delete everything at any time from Profile → Delete account.\n\n'
                'Always verify with the manufacturer and your doctor or dietitian.',
                style: TextStyle(height: 1.5, color: AppColors.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.icon, required this.title, required this.onTap, this.subtitle, this.color = AppColors.ink});

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: AppTheme.display(size: 15, weight: FontWeight.w600, color: color),
      ),
      subtitle: subtitle == null ? null : Text(subtitle!, style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.inkSoft),
      onTap: onTap,
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete account?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'This permanently deletes your profile and every saved scan. Enter your password to confirm.',
            style: TextStyle(color: AppColors.inkSoft, height: 1.4),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            obscureText: true,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Password'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: () {
            if (_password.text.isEmpty) return;
            Navigator.pop(context, _password.text);
          },
          child: const Text('Delete forever'),
        ),
      ],
    );
  }
}
