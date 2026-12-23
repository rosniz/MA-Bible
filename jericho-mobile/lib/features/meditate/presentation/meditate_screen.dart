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
                    const SizedBox(height: 24),
                    const _IdeasSection(),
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
    final recent = ref.watch(meditationsProvider).value ?? const [];
    final dateFmt = DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag());

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(meditationsProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              Bleed(
                by: 16,
                child: DawnPageHeader(
                  eyebrow: l10n.navMeditate,
                  title: l10n.meditateHeaderTitle,
                  subtitle: l10n.meditateHeaderSubtitle,
                ),
              ),
              _GuidedCard(onTap: () => context.push('/meditation/new')),
              const SizedBox(height: 10),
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
              const SizedBox(height: 14),
              const _IdeasSection(),
              if (recent.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text(l10n.myMeditations, style: fraunces(22)),
                const SizedBox(height: 10),
                for (final m in recent)
                  _MeditationRow(
                    title: m.title.isEmpty ? l10n.newMeditation : m.title,
                    subtitle: m.preview,
                    date: dateFmt.format(m.updatedAt),
                    onTap: () => context.push('/meditation/${m.id}'),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Grande invitation : ouvrir une méditation libre avec le guide.
class _GuidedCard extends StatelessWidget {
  const _GuidedCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return Material(
      color: JColors.amberSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: JColors.amberBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: JColors.background, borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.spa_outlined, color: JColors.amber, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.guidedTitle, style: fraunces(17, weight: FontWeight.w600, height: 1.2)),
                    const SizedBox(height: 4),
                    Text(l10n.guidedSubtitle, style: inter(13, color: JColors.textMuted, height: 1.35)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const CircleAvatar(
                radius: 18,
                backgroundColor: JColors.amber,
                child: Icon(Icons.arrow_forward_rounded, color: JColors.onAmber, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// « Idées de méditation » : un sujet touché lance la conversation sur lui.
class _IdeasSection extends StatelessWidget {
  const _IdeasSection();

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final ideas = [
      (Icons.local_fire_department_outlined, l10n.ideaFaith),
      (Icons.hourglass_bottom_rounded, l10n.ideaPatience),
      (Icons.shield_outlined, l10n.ideaDeliverance),
      (Icons.people_outline_rounded, l10n.ideaFamily),
      (Icons.favorite_border_rounded, l10n.ideaForgiveness),
      (Icons.explore_outlined, l10n.ideaDirection),
      (Icons.self_improvement_rounded, l10n.ideaPeace),
      (Icons.nights_stay_outlined, l10n.ideaFear),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.meditationIdeas, style: fraunces(22)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (icon, topic) in ideas)
              Material(
                color: JColors.surface,
                shape: const StadiumBorder(side: BorderSide(color: JColors.border)),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => context.push('/meditation/new?${MeditationStart(topic: topic).toQuery()}'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 18, color: JColors.amber),
                        const SizedBox(width: 6),
                        Text(_capitalize(topic), style: inter(14, weight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  static String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

/// Une méditation passée : vignette de l'aube, titre, aperçu et date.
class _MeditationRow extends StatelessWidget {
  const _MeditationRow({required this.title, required this.subtitle, required this.date, required this.onTap});

  final String title;
  final String subtitle;
  final String date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: JColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: JColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              const ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(12)),
                child: SizedBox(width: 64, height: 56, child: DawnIllustration(DawnArt.card)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: fraunces(16, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: inter(12.5, color: JColors.textMuted),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 12, color: JColors.textMuted),
                        const SizedBox(width: 4),
                        Text(date, style: inter(12, color: JColors.textMuted)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: JColors.amberSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: JColors.amberBorder),
                ),
                child: const Icon(Icons.chevron_right_rounded, color: JColors.amber, size: 22),
              ),
            ],
          ),
        ),
      ),
    ),
  );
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
      contentPadding: const EdgeInsets.fromLTRB(16, 2, 10, 2),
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
