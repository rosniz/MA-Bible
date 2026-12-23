import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../bible/bible_providers.dart';
import '../data/reading_plans.dart';
import '../plan_providers.dart';

/// Un plan : sa présentation, la lecture du jour et la liste des jours.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key, required this.planId});

  final String planId;

  Future<void> _stop(BuildContext context, WidgetRef ref) async {
    final l10n = L10n.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.planStopConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.planStop)),
        ],
      ),
    );
    if (ok == true) ref.read(planProgressProvider.notifier).stop(planId);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final plan = ref.watch(plansCatalogProvider).value?.where((p) => p.id == planId).firstOrNull;
    final bible = ref.watch(bibleRepositoryProvider).value;
    if (plan == null || bible == null) return Scaffold(appBar: AppBar());
    final progress = ref.watch(planProgressProvider)[planId];
    final total = plan.days.length;
    final next = progress?.nextDay(total);
    String reading(int day) => readingLabelFor(plan.days[day - 1], bible.book, locale);

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (progress != null)
            PopupMenuButton<String>(
              onSelected: (_) => _stop(context, ref),
              itemBuilder: (_) => [PopupMenuItem(value: 'stop', child: Text(l10n.planStop))],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          Icon(plan.icon, color: JColors.amber, size: 32),
          const SizedBox(height: 12),
          Text(plan.title(locale), style: fraunces(28, height: 1.15)),
          const SizedBox(height: 8),
          Text(plan.description(locale), style: inter(15, color: JColors.textMuted, height: 1.5)),
          const SizedBox(height: 6),
          Text(l10n.planSummary(total, plan.chapterCount), style: inter(13, weight: FontWeight.w600, color: JColors.amber)),
          const SizedBox(height: 20),
          if (progress == null)
            FilledButton(
              onPressed: () {
                ref.read(planProgressProvider.notifier).start(planId);
                context.push('/plan/$planId/day/1');
              },
              child: Text(l10n.planStart),
            )
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: progress.done.length / total,
                minHeight: 6,
                color: JColors.amber,
                backgroundColor: JColors.surfaceHigh,
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.planProgress(progress.done.length, total), style: inter(13, color: JColors.textMuted)),
            const SizedBox(height: 16),
            if (next == null)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: JColors.amberSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: JColors.amberBorder),
                ),
                child: Row(children: [
                  const Icon(Icons.emoji_events_rounded, color: JColors.amber),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l10n.planFinished, style: fraunces(18))),
                ]),
              )
            else
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/plan/$planId/day/$next'),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l10n.planToday.toUpperCase(),
                              style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.amber)),
                          const SizedBox(height: 8),
                          Text(l10n.dayN(next), style: inter(13, color: JColors.textMuted)),
                          const SizedBox(height: 2),
                          Text(reading(next), style: fraunces(20)),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      Text(l10n.read, style: inter(15, weight: FontWeight.w600, color: JColors.amber)),
                    ]),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 24),
          for (var d = 1; d <= total; d++)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: Icon(
                progress?.done.contains(d) ?? false ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: progress?.done.contains(d) ?? false
                    ? JColors.amber
                    : d == next
                        ? JColors.text
                        : JColors.border,
              ),
              title: Text(l10n.dayN(d), style: inter(13, color: JColors.textMuted)),
              subtitle: Text(reading(d),
                  style: inter(15, weight: d == next ? FontWeight.w600 : FontWeight.w400, color: JColors.text)),
              onTap: () {
                ref.read(planProgressProvider.notifier).start(planId);
                context.push('/plan/$planId/day/$d');
              },
            ),
        ],
      ),
    );
  }
}
