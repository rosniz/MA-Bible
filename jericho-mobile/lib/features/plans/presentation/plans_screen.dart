import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/reading_plans.dart';
import '../plan_providers.dart';

/// Tous les plans : ceux en cours d'abord.
class PlansScreen extends ConsumerWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final catalog = ref.watch(plansCatalogProvider).value;
    final progress = ref.watch(planProgressProvider);
    if (catalog == null) return Scaffold(appBar: AppBar());
    final active = catalog.where((p) => progress.containsKey(p.id)).toList();
    final others = catalog.where((p) => !progress.containsKey(p.id)).toList();

    Widget label(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
          child: Text(text.toUpperCase(),
              style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.textMuted)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.plansTitle, style: fraunces(20))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          Text(l10n.plansIntro, style: inter(15, color: JColors.textMuted, height: 1.5)),
          const SizedBox(height: 16),
          if (active.isNotEmpty) ...[
            label(l10n.plansActive),
            for (final p in active) PlanCard(plan: p, progress: progress[p.id]),
            const SizedBox(height: 8),
          ],
          if (others.isNotEmpty) ...[
            label(l10n.plansAll),
            for (final p in others) PlanCard(plan: p),
          ],
        ],
      ),
    );
  }
}

class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, this.progress});

  final ReadingPlan plan;
  final PlanProgress? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final locale = Localizations.localeOf(context);
    final total = plan.days.length;
    final done = progress?.done.length ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/plan/${plan.id}'),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: JColors.surfaceHigh, borderRadius: BorderRadius.circular(14)),
                  child: Icon(plan.icon, color: JColors.amber, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(plan.title(locale), style: inter(16, weight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      if (progress == null) ...[
                        Text(plan.description(locale), style: inter(13, color: JColors.textMuted, height: 1.4)),
                        const SizedBox(height: 8),
                        Text(l10n.planSummary(total, plan.chapterCount),
                            style: inter(12, weight: FontWeight.w600, color: JColors.amber)),
                      ] else ...[
                        Text(l10n.planProgress(done, total), style: inter(13, color: JColors.textMuted)),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: done / total,
                            minHeight: 5,
                            color: JColors.amber,
                            backgroundColor: JColors.surfaceHigh,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
