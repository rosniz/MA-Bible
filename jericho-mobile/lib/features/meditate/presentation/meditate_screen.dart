import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/dawn_scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_controller.dart';
import '../../combats/combat_providers.dart';
import '../../today/today_screen.dart';
import '../data/meditation.dart';
import '../meditate_providers.dart';

/// Onglet Méditer : par où commencer, puis les méditations récentes.
class MeditateScreen extends ConsumerWidget {
  const MeditateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final signedIn = ref.watch(authControllerProvider) != null;

    if (!signedIn) {
      return Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 32),
            children: [
              DawnPageHeader(
                eyebrow: l10n.navMeditate,
                title: l10n.meditateHeaderTitle,
                subtitle: l10n.meditateHeaderSubtitle,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 24),
                    Center(
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: const BoxDecoration(color: JColors.amberSurface, shape: BoxShape.circle),
                        child: const Icon(Icons.auto_awesome_rounded, size: 40, color: JColors.amber),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(l10n.meditateSignInTitle, textAlign: TextAlign.center, style: fraunces(24)),
                    const SizedBox(height: 12),
                    Text(
                      l10n.meditateSignInBody,
                      textAlign: TextAlign.center,
                      style: inter(15, color: JColors.textMuted, height: 1.5),
                    ),
                    const SizedBox(height: 28),
                    FilledButton.icon(
                      onPressed: () => context.push('/meditation/new'),
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: Text(l10n.guestTry),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.guestTryHint,
                      textAlign: TextAlign.center,
                      style: inter(13, color: JColors.textMuted),
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton(
                      onPressed: () => context.push('/welcome/account'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                      child: Text(l10n.createAccount),
                    ),
                    const SizedBox(height: 8),
                    TextButton(onPressed: () => context.push('/welcome/account?mode=login'), child: Text(l10n.login)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final verse = ref.watch(verseOfTheDayProvider).value;
    final combat = ref.watch(currentCombatProvider);
    final recent = ref.watch(meditationsProvider);
    final dateFmt = DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag());

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(meditationsProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 32),
            children: [
              DawnPageHeader(
                eyebrow: l10n.navMeditate,
                title: l10n.meditateHeaderTitle,
                subtitle: l10n.meditateHeaderSubtitle,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 4),
                    // Grande zone d'accroche : ouvre une méditation libre.
                    Material(
                      color: JColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                        side: const BorderSide(color: JColors.amberBorder),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => context.push('/meditation/new'),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.meditateHeroTitle, style: fraunces(24, height: 1.2)),
                              const SizedBox(height: 8),
                              Text(l10n.meditateHeroHint, style: inter(14, color: JColors.textMuted, height: 1.45)),
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  const Icon(Icons.mic_none_rounded, color: JColors.amber),
                                  const SizedBox(width: 10),
                                  const Icon(Icons.edit_outlined, color: JColors.amber, size: 20),
                                  const Spacer(),
                                  Text(
                                    l10n.newMeditation,
                                    style: inter(14, weight: FontWeight.w600, color: JColors.amber),
                                  ),
                                  const Icon(Icons.chevron_right_rounded, color: JColors.amber),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (verse != null)
                      _StartTile(
                        icon: Icons.wb_twilight_rounded,
                        title: l10n.meditateVerseOfDay,
                        subtitle: verse.text,
                        onTap: () => context.push('/meditation/new?${verse.meditationStart.toQuery()}'),
                      ),
                    if (combat != null)
                      _StartTile(
                        icon: combat.category.icon,
                        title: l10n.meditateMyCombat,
                        subtitle: combat.title,
                        onTap: () => context.push('/meditation/new?${MeditationStart(combatId: combat.id).toQuery()}'),
                      ),
                    const SizedBox(height: 22),
                    if ((recent.value ?? const []).isNotEmpty) ...[
                      Text(
                        l10n.recentMeditations.toUpperCase(),
                        style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.textMuted),
                      ),
                      const SizedBox(height: 6),
                      for (final m in recent.value!)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          onTap: () => context.push('/meditation/${m.id}'),
                          title: Text(
                            m.title.isEmpty ? l10n.newMeditation : m.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: inter(15, weight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            m.preview,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: inter(13, color: JColors.textMuted, height: 1.4),
                          ),
                          trailing: Text(dateFmt.format(m.updatedAt), style: inter(12, color: JColors.textMuted)),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartTile extends StatelessWidget {
  const _StartTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      contentPadding: const EdgeInsets.fromLTRB(18, 8, 14, 8),
      onTap: onTap,
      leading: Icon(icon, color: JColors.amber),
      title: Text(title, style: inter(15, weight: FontWeight.w600)),
      subtitle: Text(
        subtitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: inter(13, color: JColors.textMuted, height: 1.4),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: JColors.textMuted),
    ),
  );
}
