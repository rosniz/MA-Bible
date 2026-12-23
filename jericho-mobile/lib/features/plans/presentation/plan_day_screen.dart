import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../bible/bible_providers.dart';
import '../../meditate/data/meditation.dart';
import '../data/reading_plans.dart';
import '../plan_providers.dart';

/// La lecture d'un jour : le texte des chapitres, puis « J'ai lu » et « Méditer ».
class PlanDayScreen extends ConsumerWidget {
  const PlanDayScreen({super.key, required this.planId, required this.day});

  final String planId;
  final int day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final plan = ref.watch(plansCatalogProvider).value?.where((p) => p.id == planId).firstOrNull;
    final bible = ref.watch(bibleRepositoryProvider).value;
    if (plan == null || bible == null || day < 1 || day > plan.days.length) return Scaffold(appBar: AppBar());
    final chapters = plan.days[day - 1];
    final progress = ref.watch(planProgressProvider)[planId];
    final done = progress?.done.contains(day) ?? false;
    final scale = ref.watch(readerTextScaleProvider);

    void markRead() {
      ref.read(planProgressProvider.notifier)
        ..start(planId)
        ..setDone(planId, day, true);
      final next = ref.read(planProgressProvider)[planId]?.nextDay(plan.days.length);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(next == null ? l10n.planFinished : l10n.planDayDone(day)),
      ));
      context.pop();
    }

    void meditate() {
      final first = chapters.first;
      final verses = bible.chapter(first.bookId, first.chapter);
      context.push('/meditation/new?${MeditationStart(
        bookId: first.bookId,
        chapter: first.chapter,
        verseStart: 1,
        verseEnd: verses.isEmpty ? null : verses.last.number,
      ).toQuery()}');
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(plan.title(locale), style: inter(12, color: JColors.textMuted)),
          Text(l10n.dayN(day), style: fraunces(18)),
        ]),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
        children: [
          Text(readingLabelFor(chapters, bible.book, locale), style: inter(14, weight: FontWeight.w600, color: JColors.amber)),
          for (final c in chapters) ...[
            const SizedBox(height: 22),
            Text('${bible.book(c.bookId).name(locale)} ${c.chapter}', style: fraunces(24)),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(children: [
                for (final v in bible.chapter(c.bookId, c.chapter)) ...[
                  TextSpan(
                    text: '${v.number} ',
                    style: inter(11 * scale, weight: FontWeight.w600, color: JColors.amber),
                  ),
                  TextSpan(text: '${v.text} '),
                ],
              ]),
              style: fraunces(18 * scale, weight: FontWeight.w400, height: 1.7, color: JColors.text),
            ),
          ],
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: meditate,
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            icon: const Icon(Icons.auto_awesome_outlined),
            label: Text(l10n.planMeditate),
          ),
          const SizedBox(height: 12),
          if (done)
            TextButton.icon(
              onPressed: () => ref.read(planProgressProvider.notifier).setDone(planId, day, false),
              icon: const Icon(Icons.check_circle_rounded, color: JColors.amber),
              label: Text(l10n.planMarkUnread, style: inter(14, color: JColors.textMuted)),
            )
          else
            FilledButton.icon(
              onPressed: markRead,
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.planMarkRead),
            ),
        ],
      ),
    );
  }
}
