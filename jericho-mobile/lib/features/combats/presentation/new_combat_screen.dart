import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/dawn_scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/onboarding_state.dart';
import '../../reminders/reminder_tile.dart';
import '../combat_providers.dart';
import '../data/combat_models.dart';
import 'wall_widget.dart';

/// Nouveau combat en trois temps : le combat (catégorie et durée), les mots
/// de la personne, puis la confirmation.
class NewCombatScreen extends ConsumerStatefulWidget {
  const NewCombatScreen({super.key, this.initialCategory});

  /// Catégorie déjà choisie (depuis « Combats à découvrir ») : on passe au détail.
  final CombatCategory? initialCategory;

  @override
  ConsumerState<NewCombatScreen> createState() => _NewCombatScreenState();
}

class _NewCombatScreenState extends ConsumerState<NewCombatScreen> {
  int _step = 0;
  late CombatCategory? _category = widget.initialCategory;
  final _title = TextEditingController();
  final _intention = TextEditingController();
  int _duration = 21;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _intention.dispose();
    super.dispose();
  }

  void _back() {
    if (_step == 0) {
      context.pop();
    } else {
      setState(() => _step--);
    }
  }

  Future<void> _launch() async {
    final l10n = L10n.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final combat = await ref
          .read(combatsProvider.notifier)
          .create(
            category: _category!,
            title: _title.text,
            intention: _intention.text,
            durationDays: _duration,
            profile: (ref.read(userProfileProvider) ?? UserProfile.adult).name,
            language: Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'fr',
          );
      if (mounted) context.pushReplacement('/combat/${combat.id}');
    } catch (e) {
      setState(() {
        _busy = false;
        _error = isNetworkError(e) ? l10n.networkError : (apiErrorMessage(e) ?? l10n.errorGeneric);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    // Seule l'étape affichée est construite : les suivantes dépendent des choix faits.
    final current = switch (_step) {
      0 => _combatStep(l10n),
      1 => _detailsStep(l10n),
      _ => _confirmStep(l10n),
    };

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: _back),
          title: Text(l10n.newCombatTitle, style: fraunces(22)),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: _Stepper(step: _step, labels: [l10n.stepCombat, l10n.stepIntention, l10n.stepConfirm]),
          ),
        ),
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(key: ValueKey(_step), child: current),
          ),
        ),
      ),
    );
  }

  Widget _combatStep(L10n l10n) {
    final options = [(7, l10n.duration7Detail), (21, l10n.duration21Detail), (40, l10n.duration40Detail)];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        Bleed(
          by: 16,
          child: DawnPageHeader(title: l10n.newCombatChooseTitle, subtitle: l10n.newCombatChooseSubtitle),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 190,
          ),
          itemCount: CombatCategory.values.length,
          itemBuilder: (context, i) {
            final cat = CombatCategory.values[i];
            final selected = _category == cat;
            return _ChoiceTile(
              selected: selected,
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
              onTap: () => setState(() => _category = cat),
              child: Stack(
                children: [
                  Column(
                    children: [
                      Icon(cat.icon, color: JColors.amber, size: 30),
                      const SizedBox(height: 8),
                      Text(
                        cat.label(l10n),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: fraunces(14, weight: FontWeight.w600, height: 1.15),
                      ),
                      const SizedBox(height: 6),
                      Flexible(
                        child: Text(
                          cat.detail(l10n),
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: inter(11, color: JColors.textMuted, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                  if (selected)
                    const Positioned(
                      top: -4,
                      right: -2,
                      child: CircleAvatar(
                        radius: 11,
                        backgroundColor: JColors.amber,
                        child: Icon(Icons.check_rounded, size: 15, color: JColors.onAmber),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 28),
        Text(l10n.chooseDuration, style: fraunces(22)),
        const SizedBox(height: 4),
        Text(l10n.chooseDurationHint, style: inter(13, color: JColors.textMuted)),
        const SizedBox(height: 14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (days, detail)) in options.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _ChoiceTile(
                    selected: _duration == days,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    onTap: () => setState(() => _duration = days),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_duration == days) ...[
                              const Icon(Icons.check_rounded, size: 18, color: JColors.amber),
                              const SizedBox(width: 4),
                            ],
                            Flexible(
                              child: Text(
                                l10n.durationDays(days),
                                style: fraunces(19, weight: FontWeight.w600),
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          detail,
                          textAlign: TextAlign.center,
                          style: inter(11.5, color: JColors.textMuted, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _category == null ? null : () => setState(() => _step = 1),
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text(l10n.continueLabel),
        ),
      ],
    );
  }

  Widget _detailsStep(L10n l10n) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
    children: [
      Row(
        children: [
          Icon(_category!.icon, color: JColors.amber, size: 18),
          const SizedBox(width: 8),
          Text(
            _category!.label(l10n).toUpperCase(),
            style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.amber),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Text(l10n.newCombatDetails, style: fraunces(26, height: 1.2)),
      const SizedBox(height: 24),
      TextField(
        controller: _title,
        autofocus: true,
        maxLength: 120,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: l10n.combatTitleLabel, hintText: l10n.combatTitleHint),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _intention,
        minLines: 3,
        maxLines: 6,
        maxLength: 1000,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: l10n.combatIntentionLabel,
          hintText: l10n.combatIntentionHint,
          alignLabelWithHint: true,
        ),
      ),
      const SizedBox(height: 20),
      FilledButton.icon(
        onPressed: _title.text.trim().length < 3 ? null : () => setState(() => _step = 2),
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.arrow_forward_rounded),
        label: Text(l10n.continueLabel),
      ),
    ],
  );

  Widget _confirmStep(L10n l10n) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
    children: [
      Text(l10n.confirmCombatTitle, style: fraunces(26, height: 1.2)),
      const SizedBox(height: 16),
      DawnCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_category!.icon, color: JColors.amber, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _category!.label(l10n).toUpperCase(),
                    style: inter(11, weight: FontWeight.w600, letterSpacing: 1.4, color: JColors.amber),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(_title.text.trim(), style: fraunces(22, height: 1.25)),
            if (_intention.text.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _intention.text.trim(),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: inter(13, color: JColors.textMuted, height: 1.45),
              ),
            ],
            const SizedBox(height: 14),
            JerichoWall(stones: _duration, fallen: 0, height: 90),
            const SizedBox(height: 10),
            Text(
              '${l10n.durationDays(_duration)} · ${l10n.stonesToFall(_duration)}',
              style: inter(13, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Card(
        clipBehavior: Clip.antiAlias,
        child: const ReminderTile(contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4)),
      ),
      if (_error != null) ...[
        const SizedBox(height: 8),
        Text(_error!, style: inter(14, color: Theme.of(context).colorScheme.error)),
      ],
      const SizedBox(height: 16),
      FilledButton(
        onPressed: _busy ? null : _launch,
        child: _busy
            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(l10n.launchCombat),
      ),
    ],
  );
}

/// Barre d'étapes numérotées : 1 Combat — 2 Intention — 3 Confirmation.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.step, required this.labels});

  final int step;
  final List<String> labels;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.only(top: 15, left: 6, right: 6),
                color: i <= step ? JColors.amber : JColors.border,
              ),
            ),
          Semantics(
            selected: i == step,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= step ? JColors.amber : Colors.transparent,
                    border: Border.all(color: i <= step ? JColors.amber : JColors.textMuted, width: 1.5),
                  ),
                  child: i < step
                      ? const Icon(Icons.check_rounded, size: 18, color: JColors.onAmber)
                      : Text(
                          '${i + 1}',
                          style: inter(
                            14,
                            weight: FontWeight.w700,
                            color: i <= step ? JColors.onAmber : JColors.textMuted,
                          ),
                        ),
                ),
                const SizedBox(height: 4),
                Text(
                  labels[i],
                  style: inter(12, weight: FontWeight.w600, color: i == step ? JColors.amber : JColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.selected,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final bool selected;
  final EdgeInsetsGeometry padding;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? JColors.amberSurface : JColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: selected ? JColors.amber : JColors.border, width: selected ? 1.5 : 1),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}
