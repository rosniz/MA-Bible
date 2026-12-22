import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';

/// Coquille des 5 onglets. Le bouton « Méditer » est mis en avant au centre.
class NavShell extends StatelessWidget {
  const NavShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _go(int index) => shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final items = [
      (Icons.wb_twilight_rounded, l10n.navToday),
      (Icons.menu_book_rounded, l10n.navBible),
      (Icons.auto_awesome_rounded, l10n.navMeditate),
      (Icons.fort_rounded, l10n.navCombats),
      (Icons.person_outline_rounded, l10n.navMe),
    ];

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
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: i == 2
                        ? _CenterButton(label: items[i].$2, selected: shell.currentIndex == i, onTap: () => _go(i))
                        : _NavItem(
                            icon: items[i].$1,
                            label: items[i].$2,
                            selected: shell.currentIndex == i,
                            onTap: () => _go(i),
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
            Text(label,
                style: inter(11, weight: selected ? FontWeight.w600 : FontWeight.w500, color: color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _CenterButton extends StatelessWidget {
  const _CenterButton({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        // Le cercle déborde au-dessus de la barre (Stack sans découpe) ;
        // le libellé reste aligné sur ceux des autres onglets.
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned(
              top: -22,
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
            Positioned(
              bottom: 13,
              child: Text(label,
                  style: inter(11,
                      weight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? JColors.amber : JColors.textMuted)),
            ),
          ],
        ),
      ),
    );
  }
}
