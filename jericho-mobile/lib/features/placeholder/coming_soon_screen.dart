import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

enum Section { meditate, combats, me }

/// Écran d'attente pour les espaces qui arrivent dans les prochaines étapes.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.section});

  final Section section;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final (icon, title, intro) = switch (section) {
      Section.meditate => (Icons.auto_awesome_rounded, l10n.navMeditate, l10n.meditateIntro),
      Section.combats => (Icons.fort_rounded, l10n.navCombats, l10n.combatsIntro),
      Section.me => (Icons.person_outline_rounded, l10n.navMe, l10n.meIntro),
    };

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: fraunces(30)),
              const Spacer(),
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(color: JColors.amberSurface, shape: BoxShape.circle),
                  child: Icon(icon, size: 40, color: JColors.amber),
                ),
              ),
              const SizedBox(height: 24),
              Center(child: Text(intro, textAlign: TextAlign.center, style: fraunces(20, weight: FontWeight.w500, height: 1.4))),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  '${l10n.comingSoon} · ${l10n.comingSoonBody}',
                  textAlign: TextAlign.center,
                  style: inter(14, color: JColors.textMuted),
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
