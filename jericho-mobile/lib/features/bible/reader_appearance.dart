import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/storage/user_store_provider.dart';
import '../../core/theme.dart';
import 'bible_providers.dart';

/// Thème de la page de lecture. Le reste de l'app garde son fond de nuit.
enum ReaderTheme { night, sepia, day }

enum ReaderFont { serif, sans }

enum ReaderSpacing {
  compact(1.45),
  normal(1.6),
  airy(1.85);

  const ReaderSpacing(this.lineHeight);
  final double lineHeight;
}

typedef ReaderAppearanceState = ({ReaderTheme theme, ReaderFont font, ReaderSpacing spacing});

final readerAppearanceProvider = NotifierProvider<ReaderAppearance, ReaderAppearanceState>(ReaderAppearance.new);

class ReaderAppearance extends Notifier<ReaderAppearanceState> {
  static const _themeKey = 'reader.theme';
  static const _fontKey = 'reader.font';
  static const _spacingKey = 'reader.spacing';

  @override
  ReaderAppearanceState build() {
    final store = ref.read(userStoreProvider);
    return (
      theme: ReaderTheme.values.asNameMap()[store.getSetting(_themeKey)] ?? ReaderTheme.night,
      font: ReaderFont.values.asNameMap()[store.getSetting(_fontKey)] ?? ReaderFont.serif,
      spacing: ReaderSpacing.values.asNameMap()[store.getSetting(_spacingKey)] ?? ReaderSpacing.normal,
    );
  }

  void setTheme(ReaderTheme theme) {
    ref.read(userStoreProvider).setSetting(_themeKey, theme.name);
    state = (theme: theme, font: state.font, spacing: state.spacing);
  }

  void setFont(ReaderFont font) {
    ref.read(userStoreProvider).setSetting(_fontKey, font.name);
    state = (theme: state.theme, font: font, spacing: state.spacing);
  }

  void setSpacing(ReaderSpacing spacing) {
    ref.read(userStoreProvider).setSetting(_spacingKey, spacing.name);
    state = (theme: state.theme, font: state.font, spacing: spacing);
  }
}

/// Style du texte biblique selon la taille, la police et l'interligne choisis.
TextStyle verseTextStyle(ReaderAppearanceState a, double scale, Color color) => a.font == ReaderFont.serif
    ? fraunces(19 * scale, weight: FontWeight.w400, height: a.spacing.lineHeight, color: color)
    : inter(18 * scale, height: a.spacing.lineHeight, color: color);

/// Couleurs de la page de lecture, transmises par le thème (Theme.of(context).extension).
@immutable
class ReaderPalette extends ThemeExtension<ReaderPalette> {
  const ReaderPalette({
    required this.background,
    required this.surface,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentSurface,
    required this.accentBorder,
    required this.onAccent,
    required this.highlightAlpha,
    required this.isLight,
  });

  final Color background;
  final Color surface;
  final Color border;
  final Color text;
  final Color muted;

  /// L'or de Jéricho, assombri sur fond clair pour rester lisible.
  final Color accent;
  final Color accentSurface;
  final Color accentBorder;
  final Color onAccent;

  /// Opacité des surlignages (plus forte sur fond clair).
  final double highlightAlpha;
  final bool isLight;

  static const night = ReaderPalette(
    background: JColors.background,
    surface: JColors.surface,
    border: JColors.border,
    text: JColors.text,
    muted: JColors.textMuted,
    accent: JColors.amber,
    accentSurface: JColors.amberSurface,
    accentBorder: JColors.amberBorder,
    onAccent: JColors.onAmber,
    highlightAlpha: 0.22,
    isLight: false,
  );

  static const sepia = ReaderPalette(
    background: Color(0xFFF4ECD8),
    surface: Color(0xFFEBE0C7),
    border: Color(0xFFD5C4A1),
    text: Color(0xFF3B2F20),
    muted: Color(0xFF7A6A55),
    accent: Color(0xFF9A6410),
    accentSurface: Color(0xFFF0D9A8),
    accentBorder: Color(0xFFC99A45),
    onAccent: Color(0xFFFFF8EA),
    highlightAlpha: 0.38,
    isLight: true,
  );

  static const day = ReaderPalette(
    background: Color(0xFFFBFAF7),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFE2DFD7),
    text: Color(0xFF1E1D24),
    muted: Color(0xFF6B6878),
    accent: Color(0xFF9C6A06),
    accentSurface: Color(0xFFFBEBC6),
    accentBorder: Color(0xFFD9A94A),
    onAccent: Color(0xFFFFFFFF),
    highlightAlpha: 0.34,
    isLight: true,
  );

  static ReaderPalette forTheme(ReaderTheme theme) => switch (theme) {
    ReaderTheme.night => night,
    ReaderTheme.sepia => sepia,
    ReaderTheme.day => day,
  };

  static ReaderPalette of(BuildContext context) => Theme.of(context).extension<ReaderPalette>() ?? night;

  Color highlight(HighlightColor? c) => switch (c) {
    HighlightColor.gold => const Color(0xFFF2B544).withValues(alpha: highlightAlpha),
    HighlightColor.blue => const Color(0xFF7FA8F5).withValues(alpha: highlightAlpha),
    HighlightColor.rose => const Color(0xFFE58FA8).withValues(alpha: highlightAlpha),
    HighlightColor.green => const Color(0xFF7CC6A0).withValues(alpha: highlightAlpha),
    null => Colors.transparent,
  };

  @override
  ReaderPalette copyWith() => this;

  @override
  ReaderPalette lerp(ReaderPalette? other, double t) => t < 0.5 || other == null ? this : other;
}
