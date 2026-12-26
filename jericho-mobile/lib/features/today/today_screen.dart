import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets/dawn_scene.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../bible/bible_providers.dart';
import '../bible/data/bible_models.dart';
import '../bible/data/bible_repository.dart';
import 'daily_verse.dart';
import 'daily_verses.dart';
import '../combats/combat_providers.dart';
import '../devotions/devotion_settings.dart';
import '../devotions/presentation/devotions_screen.dart';
import '../kids/kids_data.dart';
import '../kids/presentation/kids_home_screen.dart';
import '../combats/data/combat_models.dart';
import '../combats/presentation/combats_screen.dart';
import '../plans/data/reading_plans.dart';
import '../plans/plan_providers.dart';
import '../share/share_card.dart';

/// Le verset du jour pour une date donnée (le même partout : app et widget).
VerseRef dailyVerseRef(DateTime date) {
  final dayOfYear = DateTime(date.year, date.month, date.day).difference(DateTime(date.year)).inDays;
  return dailyVerses[dayOfYear % dailyVerses.length];
}

/// Verset du jour de la liste, sans réseau.
DailyVerse? localDailyVerse(BibleRepository bible, DateTime date) {
  final v = bible.verse(bible.fromLsg(dailyVerseRef(date)));
  return v == null
      ? null
      : DailyVerse(bookId: v.bookId, chapter: v.chapter, verseStart: v.number, verseEnd: v.number, text: v.text);
}

/// Verset choisi par le serveur pour le combat en cours (null sans combat actif).
final combatVerseProvider = FutureProvider<DailyVerse?>((ref) async {
  final repo = ref.watch(combatRepositoryProvider);
  final combat = ref.watch(currentCombatProvider.select((c) => c == null ? null : (c.id, c.currentDay)));
  if (repo == null || combat == null) return null;
  return repo.verseOfTheDay();
});

/// Le verset du jour : celui du combat en cours s'il y en a un, sinon celui de la liste.
final verseOfTheDayProvider = FutureProvider<DailyVerse?>((ref) async {
  final combatVerse = ref.watch(combatVerseProvider).value;
  if (combatVerse != null) return combatVerse;
  final bible = await ref.watch(bibleRepositoryProvider.future);
  return localDailyVerse(bible, DateTime.now());
});

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(kidsModeProvider)) return const KidsHomeScreen();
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
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 32),
          children: [
            DawnHeader(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      date.toUpperCase(),
                      style: inter(12, weight: FontWeight.w600, letterSpacing: 1.6, color: JColors.amber),
                    ),
                    const SizedBox(height: 8),
                    Text(greeting, style: fraunces(26, height: 1.15)),
                    const SizedBox(height: 8),
                    FractionallySizedBox(
                      widthFactor: 0.72,
                      child: Text(l10n.todayBlessing, style: inter(13, color: JColors.textMuted, height: 1.4)),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 4),
                  DevotionCard(slot: slotFor(now)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _ShortcutChip(
                          icon: Icons.event_available_rounded,
                          label: l10n.devotionsShort,
                          onTap: () => context.push('/devotions'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ShortcutChip(
                          icon: Icons.queue_music_rounded,
                          label: l10n.worshipShort,
                          onTap: () => context.push('/worship'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (combat != null) ...[_TodayCombatCard(combat: combat), const SizedBox(height: 12)],
                  const _VerseOfTheDayCard(),
                  const SizedBox(height: 12),
                  const _ContinueReadingCard(),
                  const SizedBox(height: 10),
                  const _PlanCard(),
                  if (combat == null) ...[
                    const SizedBox(height: 10),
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
          ],
        ),
      ),
    );
  }
}

class _ShortcutChip extends StatelessWidget {
  const _ShortcutChip({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: JColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: JColors.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: JColors.amber, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: inter(13.5, weight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// « Mon combat en cours », version courte : titre, jour, mini-muraille et Prier.
class _TodayCombatCard extends StatelessWidget {
  const _TodayCombatCard({required this.combat});

  final Combat combat;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final c = combat;
    return Material(
      color: JColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: JColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/combat/${c.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(c.category.icon, size: 18, color: JColors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.myCombat,
                      style: inter(13, weight: FontWeight.w600, color: JColors.textMuted),
                    ),
                  ),
                  Text(l10n.dayOf(c.currentDay, c.durationDays), style: inter(12, color: JColors.textMuted)),
                ],
              ),
              const SizedBox(height: 6),
              Text(c.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: fraunces(19, height: 1.2)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: MiniWall(stones: c.durationDays, fallen: c.daysCompleted, height: 20),
                  ),
                  const SizedBox(width: 12),
                  if (c.todayDone)
                    Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, size: 18, color: JColors.offlineGreen),
                        const SizedBox(width: 4),
                        Text(
                          l10n.done,
                          style: inter(14, weight: FontWeight.w600, color: JColors.offlineGreen),
                        ),
                      ],
                    )
                  else
                    FilledButton.icon(
                      onPressed: () => context.push('/combat/${c.id}/day/${c.currentDay}'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      icon: const Icon(Icons.front_hand_outlined, size: 18),
                      label: Text(l10n.pray),
                    ),
                ],
              ),
            ],
          ),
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
    final reference = verse == null || repo == null ? '' : verse.reference(repo, Localizations.localeOf(context));

    void read() {
      ref.read(readerPositionProvider.notifier).open(verse!.bookId, verse.chapter);
      context.go('/bible/read');
    }

    return DawnCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.verseOfTheDay.toUpperCase(),
            style: inter(12, weight: FontWeight.w600, letterSpacing: 1.8, color: JColors.amber),
          ),
          if (verse?.combatTitle case final title?) ...[
            const SizedBox(height: 4),
            Text(
              l10n.verseForCombat(title),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: inter(12, color: JColors.textMuted),
            ),
          ],
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              verse == null ? ' ' : '« ${verse.text} »',
              key: ValueKey(verse?.text),
              style: fraunces(19, weight: FontWeight.w600, height: 1.35),
            ),
          ),
          const SizedBox(height: 10),
          Text(reference, style: inter(15, color: JColors.textMuted)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ActionTile(
                  icon: Icons.menu_book_outlined,
                  label: l10n.readPassage,
                  onTap: verse == null ? null : read,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionTile(
                  icon: Icons.headphones_outlined,
                  label: l10n.meditate,
                  onTap: verse == null
                      ? null
                      : () => context.push('/meditation/new?${verse.meditationStart.toQuery()}'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ActionTile(
                  icon: Icons.share_outlined,
                  label: l10n.share,
                  onTap: verse == null
                      ? null
                      : () => showShareSheet(
                          context,
                          ShareContent(eyebrow: l10n.verseOfTheDay, body: verse.text, reference: reference),
                        ),
                ),
              ),
            ],
          ),
        ],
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
      onTap: () => context.go('/bible/read'),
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
        padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: JColors.surfaceHigh, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: JColors.amber, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: inter(15, weight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(body, style: inter(13, color: JColors.textMuted, height: 1.4)),
                ],
              ),
            ),
            if (action != null) ...[
              const SizedBox(width: 12),
              Text(
                action!,
                style: inter(15, weight: FontWeight.w600, color: JColors.amber),
              ),
            ] else
              const Icon(Icons.chevron_right_rounded, color: JColors.textMuted),
          ],
        ),
      ),
    ),
  );
}

/// Tuile d'action sous le verset du jour : icône au-dessus du libellé.
class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: JColors.background.withValues(alpha: 0.55),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: JColors.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        child: Column(
          children: [
            Icon(icon, size: 24, color: JColors.text),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, maxLines: 1, style: inter(13, weight: FontWeight.w500)),
            ),
          ],
        ),
      ),
    ),
  );
}
