import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../features/bible/read_aloud.dart';
import '../../features/kids/kids_data.dart';
import '../audio/ambience.dart';
import '../audio/speak.dart';
import '../theme.dart';

/// Coquille des 5 onglets. Le bouton « Méditer » est mis en avant au centre.
/// En mode enfant, seuls Aujourd'hui, Bible et Moi restent.
class NavShell extends ConsumerWidget {
  const NavShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _bibleTab = 1;

  void _go(WidgetRef ref, int index) {
    // Une méditation lue à voix haute s'arrête en changeant d'onglet.
    if (index != shell.currentIndex) ref.read(speakProvider.notifier).stop();
    // En quittant la Bible, la musique d'ambiance se tait, sauf si le téléphone lit à voix haute.
    if (shell.currentIndex == _bibleTab && index != _bibleTab && ref.read(readAloudProvider) == null) {
      ref.read(ambienceProvider.notifier).stop();
    }
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final items = [
      (Icons.wb_twilight_rounded, l10n.navToday),
      (Icons.menu_book_rounded, l10n.navBible),
      (Icons.auto_awesome_rounded, l10n.navMeditate),
      (Icons.fort_rounded, l10n.navCombats),
      (Icons.person_outline_rounded, l10n.navMe),
    ];

    if (ref.watch(kidsModeProvider)) {
      const kidsTabs = [0, 1, 4];
      return Scaffold(
        body: shell,
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            color: JColors.navBar,
            border: Border(top: BorderSide(color: Color(0xFF23253A))),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 68,
              child: Row(
                children: [
                  for (final i in kidsTabs)
                    Expanded(
                      child: _NavItem(
                        icon: items[i].$1,
                        label: items[i].$2,
                        selected: shell.currentIndex == i,
                        onTap: () => _go(ref, i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: shell,
      // Le cercle « Méditer » dépasse de la barre : la zone de 22 px au-dessus
      // fait partie du widget pour que tout le cercle reste touchable.
      bottomNavigationBar: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: _circleOverhang),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: JColors.navBar,
                border: Border(top: BorderSide(color: Color(0xFF23253A))),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 68,
                  child: Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: i == 2
                              ? _CenterLabel(
                                  label: items[i].$2,
                                  selected: shell.currentIndex == i,
                                  onTap: () => _go(ref, i),
                                )
                              : _NavItem(
                                  icon: items[i].$1,
                                  label: items[i].$2,
                                  selected: shell.currentIndex == i,
                                  onTap: () => _go(ref, i),
                                ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: _CenterCircle(label: items[2].$2, onTap: () => _go(ref, 2)),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? JColors.amber : JColors.textMuted;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: inter(11, weight: selected ? FontWeight.w600 : FontWeight.w500, color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

const _circleOverhang = 22.0;

/// Libellé de l'onglet central, aligné sur ceux des autres onglets.
class _CenterLabel extends StatelessWidget {
  const _CenterLabel({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: ExcludeSemantics(
          child: Text(
            label,
            style: inter(
              11,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? JColors.amber : JColors.textMuted,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Le cercle doré « Méditer », posé à cheval sur le haut de la barre.
class _CenterCircle extends StatelessWidget {
  const _CenterCircle({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: JColors.amber,
          shape: BoxShape.circle,
          border: Border.all(color: JColors.background, width: 4),
          boxShadow: const [BoxShadow(color: Color(0x40F2B544), blurRadius: 18)],
        ),
        child: const Icon(Icons.auto_awesome_rounded, color: JColors.onAmber, size: 24),
      ),
    ),
  );
}
