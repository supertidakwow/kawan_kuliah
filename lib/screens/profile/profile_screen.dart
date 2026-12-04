import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme.dart';
import '../../widgets/avatars/avatar_circle.dart';
import '../../widgets/buttons/link_text.dart';
import '../../widgets/buttons/outline_button.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/dialogs/app_dialogs.dart';
import '../../widgets/inputs/app_switch.dart';
import '../../widgets/navigation/plain_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Log Out',
      body: Text(
        'Apakah kamu yakin ingin keluar dari akun ini?',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: context.palette.textBody),
      ),
      confirmLabel: 'Log Out',
    );
    if (confirmed != true || !context.mounted) return;
    ref.read(authProvider.notifier).logout();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final user = ref.watch(authProvider).user;
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: p.softBg,
      body: Column(
        children: [
          const PlainHeader(title: 'Profile', showBack: false),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 110),
              children: [
                Center(child: AvatarCircle(size: 96, showPhoto: user.hasPhoto)),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    user.name,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: p.textPrimary),
                  ),
                ),
                const SizedBox(height: 2),
                Center(
                  child: Text(user.email, style: TextStyle(fontSize: 14, color: p.textBody)),
                ),
                const SizedBox(height: 20),
                Center(
                  child: SizedBox(
                    width: 200,
                    child: PrimaryButton(label: 'Edit profile', onPressed: () => context.push('/profile/edit')),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: LinkText(label: 'Ubah Password', onPressed: () => context.push('/profile/password')),
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.primary.withValues(alpha: 0.6)),
                  ),
                  child: Column(
                    children: [
                      _switchRow(
                        context,
                        'Notifikasi pengingat belajar',
                        settings.notifReminder,
                        (value) => ref.read(settingsProvider.notifier).setNotifReminder(value),
                      ),
                      _switchRow(
                        context,
                        'Mode Gelap',
                        settings.themeMode == ThemeMode.dark,
                        (value) => ref.read(settingsProvider.notifier).toggleDarkMode(value),
                      ),
                      _switchRow(
                        context,
                        'Notifikasi forum',
                        settings.notifForum,
                        (value) => ref.read(settingsProvider.notifier).setNotifForum(value),
                      ),
                      _switchRow(
                        context,
                        'Privasi forum',
                        settings.forumPrivacy,
                        (value) => ref.read(settingsProvider.notifier).setForumPrivacy(value),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: SizedBox(
                    width: 200,
                    child: OutlineButton(label: 'FAQ', onPressed: () => context.push('/faq')),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: SizedBox(
                    width: 200,
                    child: PrimaryButton(
                      label: 'Log Out',
                      color: p.danger,
                      icon: Icons.logout_rounded,
                      onPressed: () => _logout(context, ref),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _switchRow(BuildContext context, String label, bool value, ValueChanged<bool> onChanged) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 14, color: p.primaryStrong)),
          ),
          AppSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}




