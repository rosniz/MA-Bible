import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../bible/bible_providers.dart';
import '../home_widget/home_widget_sync.dart';
import '../onboarding/onboarding_state.dart';
import '../reminders/reminder_tile.dart';

class MeScreen extends ConsumerWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final user = ref.watch(authControllerProvider);
    final profile = ref.watch(userProfileProvider);
    final favorites = ref.watch(favoritesProvider).length;
    final notes = ref.watch(notesProvider).length;

    final profileLabel = switch (profile) {
      UserProfile.child => l10n.profileChild,
      UserProfile.youth => l10n.profileYouth,
      UserProfile.adult => l10n.profileAdult,
      UserProfile.family => l10n.profileFamily,
      UserProfile.ministry => l10n.profileMinistry,
      null => '—',
    };

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Text(l10n.navMe, style: fraunces(30)),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.account.toUpperCase(),
                        style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.amber)),
                    const SizedBox(height: 12),
                    if (user != null) ...[
                      Text(user.firstName, style: fraunces(22)),
                      const SizedBox(height: 4),
                      Text(user.email, style: inter(14, color: JColors.textMuted)),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () => ref.read(authControllerProvider.notifier).logout(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: JColors.text,
                          side: const BorderSide(color: JColors.border),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(l10n.logout),
                      ),
                    ] else ...[
                      Text(l10n.notSignedIn, style: inter(15, height: 1.5)),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: () => context.push('/welcome/account'), child: Text(l10n.createAccount)),
                      const SizedBox(height: 4),
                      Center(
                        child: TextButton(
                          onPressed: () => context.push('/welcome/account?mode=login'),
                          child: Text(l10n.login, style: inter(15, weight: FontWeight.w500, color: JColors.amber)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    leading: const Icon(Icons.person_outline_rounded, color: JColors.amber),
                    title: Text(l10n.myProfile, style: inter(16, weight: FontWeight.w500)),
                    subtitle: Text(profileLabel, style: inter(13, color: JColors.textMuted)),
                    trailing: Text(l10n.change, style: inter(14, weight: FontWeight.w600, color: JColors.amber)),
                    onTap: () => context.push('/welcome/profile?edit=1'),
                  ),
                  const Divider(height: 1, indent: 20, endIndent: 20),
                  const ReminderTile(),
                  const Divider(height: 1, indent: 20, endIndent: 20),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    leading: const Icon(Icons.wallpaper_rounded, color: JColors.amber),
                    title: Text(l10n.wallpaperTitle, style: inter(16, weight: FontWeight.w500)),
                    subtitle: Text(l10n.wallpaperBody, style: inter(13, color: JColors.textMuted)),
                    trailing: const Icon(Icons.chevron_right_rounded, color: JColors.textMuted),
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      if (!await openWallpaperPicker()) {
                        messenger.showSnackBar(SnackBar(content: Text(l10n.wallpaperUnavailable)));
                      }
                    },
                  ),
                  const Divider(height: 1, indent: 20, endIndent: 20),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    leading: const Icon(Icons.star_outline_rounded, color: JColors.amber),
                    title: Text(l10n.favoritesCount(favorites), style: inter(16, weight: FontWeight.w500)),
                  ),
                  const Divider(height: 1, indent: 20, endIndent: 20),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    leading: const Icon(Icons.sticky_note_2_outlined, color: JColors.amber),
                    title: Text(l10n.notesCount(notes), style: inter(16, weight: FontWeight.w500)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
