import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_client.dart';
import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../onboarding/onboarding_state.dart';
import '../../reminders/reminder_tile.dart';
import '../combat_providers.dart';
import '../data/combat_models.dart';

/// Nouveau combat en trois temps : la catégorie, les mots de la personne,
/// puis la durée.
class NewCombatScreen extends ConsumerStatefulWidget {
  const NewCombatScreen({super.key, this.initialCategory});

  /// Catégorie déjà choisie (depuis « Combats à découvrir ») : on passe au détail.
  final CombatCategory? initialCategory;

  @override
  ConsumerState<NewCombatScreen> createState() => _NewCombatScreenState();
}

class _NewCombatScreenState extends ConsumerState<NewCombatScreen> {
  late int _step = widget.initialCategory == null ? 0 : 1;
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
      0 => _categoryStep(l10n),
      1 => _detailsStep(l10n),
      _ => _durationStep(l10n),
    };

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: _back),
          title: Text(l10n.newCombatTitle, style: inter(16, weight: FontWeight.w600)),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i <= _step ? JColors.amber : JColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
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

  Widget _categoryStep(L10n l10n) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
    children: [
      Text(l10n.newCombatCategory, style: fraunces(26, height: 1.2)),
      const SizedBox(height: 20),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.35,
        children: [
          for (final cat in CombatCategory.values)
            _ChoiceTile(
              selected: _category == cat,
              onTap: () => setState(() {
                _category = cat;
                _step = 1;
              }),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(cat.icon, color: JColors.amber, size: 26),
                  Text(cat.label(l10n), style: inter(15, weight: FontWeight.w600, height: 1.25)),
                ],
              ),
            ),
        ],
      ),
    ],
  );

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
      FilledButton(
        onPressed: _title.text.trim().length < 3 ? null : () => setState(() => _step = 2),
        child: Text(l10n.continueLabel),
      ),
    ],
  );

  Widget _durationStep(L10n l10n) {
    final options = [(7, l10n.duration7Detail), (21, l10n.duration21Detail), (40, l10n.duration40Detail)];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Text(l10n.newCombatDuration, style: fraunces(26, height: 1.2)),
        const SizedBox(height: 20),
        for (final (days, detail) in options) ...[
          _ChoiceTile(
            selected: _duration == days,
            onTap: () => setState(() => _duration = days),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text('$days', style: fraunces(32, color: _duration == days ? JColors.amber : JColors.text)),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.durationDays(days), style: inter(16, weight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(detail, style: inter(13, color: JColors.textMuted)),
                    ],
                  ),
                ),
                if (_duration == days) const Icon(Icons.check_circle_rounded, color: JColors.amber),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 4),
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
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({required this.selected, required this.onTap, required this.child});

  final bool selected;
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
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}
