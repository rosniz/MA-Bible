import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../bible_providers.dart';
import '../reader_appearance.dart';

/// Réglages d'affichage de la lecture : taille, thème, police, interligne, avec un aperçu.
Future<void> showReaderAppearanceSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: JColors.surface,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => const _ReaderAppearanceSheet(),
);

class _ReaderAppearanceSheet extends ConsumerWidget {
  const _ReaderAppearanceSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = L10n.of(context);
    final a = ref.watch(readerAppearanceProvider);
    final scale = ref.watch(readerTextScaleProvider);
    final appearance = ref.read(readerAppearanceProvider.notifier);
    final palette = ReaderPalette.forTheme(a.theme);
    const steps = ReaderTextScale.steps;

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        text,
        style: inter(13, weight: FontWeight.w600, color: JColors.textMuted),
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.readerAppearance, style: fraunces(24, color: JColors.text)),
            const SizedBox(height: 14),
            // Aperçu : un verset tel qu'il s'affichera.
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
              decoration: BoxDecoration(
                color: palette.background,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: palette.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 6 * scale, right: 10),
                    child: Text(
                      '1',
                      style: inter(13 * scale, weight: FontWeight.w500, color: palette.muted),
                    ),
                  ),
                  Expanded(child: Text(l10n.previewVerse, style: verseTextStyle(a, scale, palette.text))),
                ],
              ),
            ),
            label(l10n.textSize),
            Row(
              children: [
                Text('A', style: fraunces(15, color: JColors.textMuted)),
                Expanded(
                  child: Slider(
                    value: steps.indexOf(scale).clamp(0, steps.length - 1).toDouble(),
                    max: (steps.length - 1).toDouble(),
                    divisions: steps.length - 1,
                    label: '${(scale * 100).round()} %',
                    activeColor: JColors.amber,
                    inactiveColor: JColors.border,
                    onChanged: (v) => ref.read(readerTextScaleProvider.notifier).set(steps[v.round()]),
                  ),
                ),
                Text('A', style: fraunces(24, color: JColors.text)),
              ],
            ),
            label(l10n.readerTheme),
            Row(
              children: [
                for (final (theme, name) in [
                  (ReaderTheme.night, l10n.themeNight),
                  (ReaderTheme.sepia, l10n.themeSepia),
                  (ReaderTheme.day, l10n.themeDay),
                ]) ...[
                  if (theme != ReaderTheme.night) const SizedBox(width: 10),
                  Expanded(
                    child: _ThemeChoice(
                      palette: ReaderPalette.forTheme(theme),
                      label: name,
                      selected: a.theme == theme,
                      onTap: () => appearance.setTheme(theme),
                    ),
                  ),
                ],
              ],
            ),
            label(l10n.readerFont),
            _Segments<ReaderFont>(
              value: a.font,
              onChanged: appearance.setFont,
              options: [
                (ReaderFont.serif, l10n.fontClassic, fraunces(15, color: JColors.text)),
                (ReaderFont.sans, l10n.fontModern, inter(15, weight: FontWeight.w500, color: JColors.text)),
              ],
            ),
            label(l10n.lineSpacing),
            _Segments<ReaderSpacing>(
              value: a.spacing,
              onChanged: appearance.setSpacing,
              options: [
                (ReaderSpacing.compact, l10n.spacingCompact, null),
                (ReaderSpacing.normal, l10n.spacingNormal, null),
                (ReaderSpacing.airy, l10n.spacingAiry, null),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Une vignette de thème : la page en miniature et son nom.
class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({required this.palette, required this.label, required this.selected, required this.onTap});

  final ReaderPalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              height: 64,
              width: double.infinity,
              decoration: BoxDecoration(
                color: palette.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: selected ? JColors.amber : palette.border, width: selected ? 2.5 : 1),
              ),
              alignment: Alignment.center,
              child: ExcludeSemantics(
                child: Text('Aa', style: fraunces(22, color: palette.text)),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: inter(13, weight: selected ? FontWeight.w600 : FontWeight.w400, color: JColors.text),
            ),
          ],
        ),
      ),
    );
  }
}

/// Choix exclusif en pastilles (police, interligne).
class _Segments<T> extends StatelessWidget {
  const _Segments({required this.value, required this.onChanged, required this.options});

  final T value;
  final ValueChanged<T> onChanged;
  final List<(T, String, TextStyle?)> options;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (i, (option, text, style)) in options.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              button: true,
              selected: option == value,
              child: Material(
                color: option == value ? JColors.amberSurface : JColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: option == value ? JColors.amber : JColors.border),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onChanged(option),
                  child: SizedBox(
                    height: 46,
                    child: Center(
                      child: Text(
                        text,
                        style: style ?? inter(14, weight: FontWeight.w500, color: JColors.text),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
