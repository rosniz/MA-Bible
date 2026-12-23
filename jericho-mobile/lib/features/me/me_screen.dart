import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/language.dart';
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
                  const _LanguageTile(),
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

/// Langue de l'app, et donc de la Bible (Segond en français, World English Bible en anglais).
class _LanguageTile extends ConsumerWidget {
  const _LanguageTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final choice = ref.watch(appLanguageProvider);
    String label(AppLanguage l) => switch (l) {
          AppLanguage.system => l10n.languageSystem,
          AppLanguage.fr => 'Français',
          AppLanguage.en => 'English',
        };
    final bible = ref.watch(appLocaleProvider).languageCode == 'en' ? 'World English Bible' : 'Louis Segond 1910';

    Future<void> pick() async {
      final picked = await showModalBottomSheet<AppLanguage>(
        context: context,
        backgroundColor: JColors.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                child: Text(l10n.languageTitle, style: fraunces(22)),
              ),
              for (final l in AppLanguage.values)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  title: Text(label(l), style: inter(16, weight: FontWeight.w500)),
                  subtitle: l == AppLanguage.system
                      ? null
                      : Text(l == AppLanguage.fr ? 'Bible : Louis Segond 1910' : 'Bible: World English Bible',
                          style: inter(13, color: JColors.textMuted)),
                  trailing: l == choice ? const Icon(Icons.check_rounded, color: JColors.amber) : null,
                  onTap: () => Navigator.pop(ctx, l),
                ),
            ]),
          ),
        ),
      );
      if (picked != null) ref.read(appLanguageProvider.notifier).set(picked);
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: const Icon(Icons.translate_rounded, color: JColors.amber),
      title: Text(l10n.languageTitle, style: inter(16, weight: FontWeight.w500)),
      subtitle: Text('${label(choice)} · $bible', style: inter(13, color: JColors.textMuted)),
      trailing: const Icon(Icons.chevron_right_rounded, color: JColors.textMuted),
      onTap: pick,
    );
  }
}
