import 'package:material_ui/material_ui.dart';

/// Palette « Aube sur les murailles » : nuit indigo + lumière ambrée de l'aube.
abstract final class JColors {
  static const background = Color(0xFF0E0F1A);
  static const surface = Color(0xFF181A2B);
  static const surfaceHigh = Color(0xFF22243A);
  static const border = Color(0xFF2C2F4A);
  static const navBar = Color(0xFF12131F);
  static const text = Color(0xFFF3EFE6);
  static const textMuted = Color(0xFFA9A6B8);
  static const amber = Color(0xFFF2B544);
  static const onAmber = Color(0xFF1A1205);
  static const amberSurface = Color(0xFF1E1A12);
  static const amberBorder = Color(0xFF4A3A18);
  static const stone = Color(0xFF3A3652);
  static const prayerNight = Color(0xFF05060B);
  static const offlineGreen = Color(0xFF9FD3B4);

  /// Teintes de surlignage (fond semi-transparent sous le texte).
  static const highlightGold = Color(0x38F2B544);
  static const highlightBlue = Color(0x387FA8F5);
  static const highlightRose = Color(0x38E58FA8);
  static const highlightGreen = Color(0x387CC6A0);
}

/// Polices variables embarquées : on fixe l'axe `wght` explicitement
/// pour que le poids soit identique sur tous les appareils.
TextStyle fraunces(double size, {FontWeight weight = FontWeight.w600, double? height, Color? color}) =>
    TextStyle(
      fontFamily: 'Fraunces',
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: height,
      color: color,
    );

TextStyle inter(double size, {FontWeight weight = FontWeight.w400, double? height, Color? color, double? letterSpacing}) =>
    TextStyle(
      fontFamily: 'Inter',
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: height,
      color: color,
      letterSpacing: letterSpacing,
    );

ThemeData buildJerichoTheme() {
  const scheme = ColorScheme.dark(
    primary: JColors.amber,
    onPrimary: JColors.onAmber,
    secondary: JColors.amber,
    onSecondary: JColors.onAmber,
    surface: JColors.surface,
    onSurface: JColors.text,
    surfaceContainerHighest: JColors.surfaceHigh,
    outline: JColors.border,
    error: Color(0xFFF08A7E),
  );

  final textTheme = TextTheme(
    displaySmall: fraunces(32, height: 1.15),
    headlineMedium: fraunces(28, height: 1.15),
    headlineSmall: fraunces(22, height: 1.25),
    titleLarge: inter(18, weight: FontWeight.w600),
    titleMedium: inter(16, weight: FontWeight.w600),
    bodyLarge: inter(16, height: 1.5),
    bodyMedium: inter(15, height: 1.5),
    bodySmall: inter(13, height: 1.4, color: JColors.textMuted),
    labelLarge: inter(15, weight: FontWeight.w600),
    labelSmall: inter(11, weight: FontWeight.w600, letterSpacing: 1.4),
  ).apply(bodyColor: JColors.text, displayColor: JColors.text);

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: JColors.background,
    fontFamily: 'Inter',
    textTheme: textTheme,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: JColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: fraunces(22),
    ),
    cardTheme: CardThemeData(
      color: JColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: JColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: JColors.amber,
        foregroundColor: JColors.onAmber,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: inter(16, weight: FontWeight.w600),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: JColors.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: JColors.border,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: JColors.surface,
      hintStyle: inter(15, color: JColors.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: const BorderSide(color: JColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: const BorderSide(color: JColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(999),
        borderSide: const BorderSide(color: JColors.amber),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: JColors.surfaceHigh,
      contentTextStyle: inter(14, color: JColors.text),
      actionTextColor: JColors.amber,
      behavior: SnackBarBehavior.floating,
    ),
    dividerColor: JColors.border,
  );
}
