import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../bible/bible_providers.dart';
import '../bible/data/bible_models.dart';
import '../combats/combat_providers.dart';
import '../combats/presentation/combats_screen.dart';
import '../meditate/data/meditation.dart';
import '../plans/data/reading_plans.dart';
import '../plans/plan_providers.dart';
import '../share/share_card.dart';

/// Versets du jour : choisis pour encourager, fortifier et équiper au combat.
/// Le verset change chaque jour, sans réseau.
// TODO(api) : remplacer par le verset du jour personnalisé (profil, combat en cours).
const dailyVerses = <VerseRef>[
  (bookId: 6, chapter: 6, verse: 20),
  (bookId: 6, chapter: 1, verse: 9),
  (bookId: 19, chapter: 23, verse: 1),
  (bookId: 19, chapter: 46, verse: 2),
  (bookId: 19, chapter: 91, verse: 1),
  (bookId: 20, chapter: 3, verse: 5),
  (bookId: 23, chapter: 40, verse: 31),
  (bookId: 23, chapter: 41, verse: 10),
  (bookId: 23, chapter: 54, verse: 17),
  (bookId: 24, chapter: 29, verse: 11),
  (bookId: 24, chapter: 33, verse: 3),
  (bookId: 40, chapter: 11, verse: 28),
  (bookId: 43, chapter: 14, verse: 27),
  (bookId: 43, chapter: 16, verse: 33),
  (bookId: 45, chapter: 8, verse: 28),
  (bookId: 45, chapter: 8, verse: 37),
  (bookId: 47, chapter: 10, verse: 4),
  (bookId: 48, chapter: 6, verse: 9),
  (bookId: 49, chapter: 6, verse: 10),
  (bookId: 50, chapter: 4, verse: 6),
  (bookId: 50, chapter: 4, verse: 13),
  (bookId: 55, chapter: 1, verse: 7),
  (bookId: 58, chapter: 11, verse: 1),
  (bookId: 59, chapter: 4, verse: 7),
  (bookId: 62, chapter: 4, verse: 4),
  (bookId: 62, chapter: 5, verse: 4),
];

/// Le verset du jour pour une date donnée (le même partout : app et widget).
VerseRef dailyVerseRef(DateTime date) {
  final dayOfYear = DateTime(date.year, date.month, date.day).difference(DateTime(date.year)).inDays;
  return dailyVerses[dayOfYear % dailyVerses.length];
}

final verseOfTheDayProvider = FutureProvider<Verse?>((ref) async {
  final repo = await ref.watch(bibleRepositoryProvider.future);
  return repo.verse(dailyVerseRef(DateTime.now()));
});

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final now = DateTime.now();
    final date = toBeginningOfSentenceCase(DateFormat.MMMMEEEEd(locale.toLanguageTag()).format(now));
    final hello = now.hour < 18 ? l10n.greetingMorning : l10n.greetingEvening;
    final name = ref.watch(authControllerProvider)?.firstName ?? '';
    final greeting = name.isEmpty ? hello : l10n.greetingName(hello, name);
    final combat = ref.watch(currentCombatProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Text(date, style: inter(13, color: JColors.textMuted)),
            const SizedBox(height: 4),
            Text(greeting, style: fraunces(30, height: 1.15)),
            const SizedBox(height: 20),
            if (combat != null) ...[
              Text(l10n.myCombat.toUpperCase(),
                  style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.textMuted)),
              const SizedBox(height: 10),
              CombatCard(combat: combat, compact: true),
              const SizedBox(height: 16),
            ],
            const _VerseOfTheDayCard(),
            const SizedBox(height: 16),
            const _ContinueReadingCard(),
            const SizedBox(height: 16),
            const _PlanCard(),
            if (combat == null) ...[
              const SizedBox(height: 16),
              _TeaserCard(
                icon: Icons.fort_rounded,
                title: l10n.navCombats,
                body: l10n.combatsIntro,
                onTap: () => context.go('/combats'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VerseOfTheDayCard extends ConsumerWidget {
  const _VerseOfTheDayCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final verse = ref.watch(verseOfTheDayProvider).value;
    final repo = ref.watch(bibleRepositoryProvider).value;
    final reference = verse == null || repo == null
        ? ''
        : '${repo.book(verse.bookId).name(Localizations.localeOf(context))} ${verse.chapter}:${verse.number}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.verseOfTheDay, style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.amber)),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                verse == null ? ' ' : '« ${verse.text} »',
                key: ValueKey(verse?.ref),
                style: fraunces(20, weight: FontWeight.w500, height: 1.45),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Text(reference, style: inter(14, color: JColors.textMuted))),
                _RoundIconButton(
                  icon: Icons.auto_awesome_outlined,
                  tooltip: l10n.meditate,
                  onTap: verse == null
                      ? null
                      : () => context.push('/meditation/new?${MeditationStart(bookId: verse.bookId, chapter: verse.chapter, verseStart: verse.number).toQuery()}'),
                ),
                const SizedBox(width: 8),
                _RoundIconButton(
                  icon: Icons.ios_share_rounded,
                  tooltip: l10n.share,
                  onTap: verse == null
                      ? null
                      : () => showShareSheet(
                          context, ShareContent(eyebrow: l10n.verseOfTheDay, body: verse.text, reference: reference)),
                ),
                const SizedBox(width: 8),
                _RoundIconButton(
                  icon: Icons.menu_book_outlined,
                  tooltip: l10n.read,
                  onTap: verse == null
                      ? null
                      : () {
                          ref.read(readerPositionProvider.notifier).open(verse.bookId, verse.chapter);
                          context.go('/bible');
                        },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Lecture du jour du plan en cours, ou invitation à en choisir un.
class _PlanCard extends ConsumerWidget {
  const _PlanCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final current = ref.watch(currentPlanProvider);
    final bible = ref.watch(bibleRepositoryProvider).value;
    if (current == null || bible == null) {
      return _TeaserCard(
        icon: Icons.event_note_rounded,
        title: l10n.plansTitle,
        body: l10n.plansIntro,
        onTap: () => context.push('/plans'),
      );
    }
    final (:plan, :day) = current;
    return _TeaserCard(
      icon: plan.icon,
      title: '${l10n.planToday} · ${l10n.dayN(day)}',
      body: '${readingLabelFor(plan.days[day - 1], bible.book, locale)}\n${plan.title(locale)}',
      action: l10n.read,
      onTap: () => context.push('/plan/${plan.id}/day/$day'),
    );
  }
}

class _ContinueReadingCard extends ConsumerWidget {
  const _ContinueReadingCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final repo = ref.watch(bibleRepositoryProvider).value;
    final pos = ref.watch(readerPositionProvider);
    final title = repo == null ? '' : '${repo.book(pos.bookId).name(Localizations.localeOf(context))} ${pos.chapter}';

    return _TeaserCard(
      icon: Icons.menu_book_rounded,
      title: l10n.continueReading,
      body: title,
      action: l10n.read,
      onTap: () => context.go('/bible'),
    );
  }
}

class _TeaserCard extends StatelessWidget {
  const _TeaserCard({required this.icon, required this.title, required this.body, required this.onTap, this.action});

  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 20, 18),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: JColors.surfaceHigh, borderRadius: BorderRadius.circular(14)),
                  child: Icon(icon, color: JColors.amber, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: inter(16, weight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(body, style: inter(13, color: JColors.textMuted, height: 1.4)),
                    ],
                  ),
                ),
                if (action != null) ...[
                  const SizedBox(width: 12),
                  Text(action!, style: inter(15, weight: FontWeight.w600, color: JColors.amber)),
                ] else
                  const Icon(Icons.chevron_right_rounded, color: JColors.textMuted),
              ],
            ),
          ),
        ),
      );
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Material(
          color: JColors.surfaceHigh,
          shape: const CircleBorder(side: BorderSide(color: JColors.border)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(dimension: 44, child: Icon(icon, size: 20)),
          ),
        ),
      );
}
