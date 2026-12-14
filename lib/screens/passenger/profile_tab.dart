import 'package:flutter/material.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/ui.dart';
import '../auth/sign_in_screen.dart';

/// P14 · Profile: account, saved routes, payment methods, alerts and sign-out.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    void soon(String what) => showToast(context, '$what: coming in the next version');
    return SafeArea(
      child: Column(children: [
        TopBar('Profile', back: false, action: Icons.edit_outlined, onAction: () => _editProfile(context)),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              CardBox(
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  AvatarCircle(s.initials, size: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.passengerName, style: T.h3),
                      const SizedBox(height: 2),
                      Text(s.passengerPhone, style: T.label),
                      Text(s.passengerEmail, style: T.caption),
                    ]),
                  ),
                  ChipTag((s.user?.phoneVerified ?? true) ? 'Verified' : 'Not verified', tone: (s.user?.phoneVerified ?? true) ? Tone.success : Tone.warning),
                ]),
              ),
              const Overline('Travel'),
              _Group(children: [
                MenuRow(Icons.route_outlined, 'Saved routes', 'Kahathuduwa → Galle and 2 more', onTap: () => soon('Saved routes')),
                MenuRow(Icons.credit_card, 'Payment methods', 'Visa •••• 4417 · mobile wallet', onTap: () => soon('Payment methods')),
              ]),
              const Overline('Alerts'),
              _Group(children: [
                MenuRow(Icons.notifications_none, 'Bus arrival alerts', 'When your bus is 5 min away', toggle: s.arrivalAlerts, onToggle: (v) => s.setAlerts(arrival: v)),
                MenuRow(Icons.schedule, 'Delay alerts', 'If your bus runs late', toggle: s.delayAlerts, onToggle: (v) => s.setAlerts(delay: v)),
              ]),
              const Overline('App'),
              _Group(children: [
                MenuRow(Icons.language, 'Language', 'English', onTap: () => soon('Language')),
                MenuRow(Icons.info_outline, 'Help & support', 'FAQs and contact', onTap: () => soon('Help')),
                MenuRow(Icons.restart_alt, 'Reset demo data', 'Clears bookings and accounts saved on this phone', onTap: () => _resetData(context)),
                MenuRow(Icons.logout, 'Sign out', null, danger: true, onTap: () {
                  s.signOut();
                  goHome(context, const SignInScreen());
                }),
              ]),
            ],
          ),
        ),
      ]),
    );
  }
}

Future<void> _editProfile(BuildContext context) async {
  final s = AppScope.read(context);
  final name = TextEditingController(text: s.user?.name ?? '');
  final email = TextEditingController(text: s.user?.email ?? '');
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Edit profile'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        AppInput('Full name', controller: name, icon: Icons.person_outline),
        const SizedBox(height: 12),
        AppInput('Email', controller: email, icon: Icons.mail_outline, keyboard: TextInputType.emailAddress),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Save')),
      ],
    ),
  );
  if (ok == true) s.updateProfile(name: name.text, email: email.text);
}

Future<void> _resetData(BuildContext context) async {
  final s = AppScope.read(context);
  final nav = Navigator.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Reset demo data?'),
      content: const Text('This deletes the accounts, tickets and seat changes saved on this phone and puts back the sample data. It cannot be undone.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Reset')),
      ],
    ),
  );
  if (ok != true) return;
  await s.resetAll();
  nav.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const SignInScreen()), (r) => false);
}

class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
      child: Column(children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: AppColors.border),
          children[i],
        ],
      ]),
    );
  }
}

/// The Figma "Menu Row" component (chevron or switch at the end).
class MenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final bool? toggle;
  final ValueChanged<bool>? onToggle;
  final bool danger;

  const MenuRow(this.icon, this.title, this.value, {super.key, this.onTap, this.toggle, this.onToggle, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final fg = danger ? AppColors.dangerText : AppColors.text;
    return InkWell(
      onTap: toggle == null ? onTap : () => onToggle?.call(!toggle!),
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          IconTile(icon, size: 42, bg: danger ? AppColors.dangerSoft : AppColors.background, fg: danger ? AppColors.dangerText : AppColors.textSecondary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: T.bodyStrong.copyWith(color: fg)),
              if (value != null) Text(value!, style: T.caption.copyWith(fontSize: 13)),
            ]),
          ),
          if (toggle != null)
            Switch(value: toggle!, onChanged: onToggle, activeTrackColor: AppColors.primary)
          else
            Icon(Icons.chevron_right, color: danger ? AppColors.dangerText : AppColors.textMuted),
        ]),
      ),
    );
  }
}
