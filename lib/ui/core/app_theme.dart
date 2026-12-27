import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Shared safe bottom padding for modal sheets so action buttons (like «Понятно»)
/// never clip behind Android gesture bars, 3-button navbars, or the keyboard.
double sheetBottomPadding(BuildContext context, {double min = 20}) {
  final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
  final navBottom = math.max(
    MediaQuery.viewPaddingOf(context).bottom,
    MediaQuery.paddingOf(context).bottom,
  );
  return viewInsetsBottom + math.max(min, navBottom + 16);
}

/// Signature Finora v4.1 palette:
/// - Light: Warm Editorial Cream paper + Deep Carbon ink + Emerald Mint, Honey Gold & Cobalt.
/// - Dark: Deep Carbon Obsidian + Warm Chalk + Electric Mint, Solar Gold & Ice Blue.
/// Zero generic Material blue-gray box-soup; crisp borderless tonal surfaces.
@immutable
class PocketColors extends ThemeExtension<PocketColors> {
  const PocketColors({
    required this.canvas,
    required this.card,
    required this.cardTint,
    required this.border,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.teal,
    required this.tealContainer,
    required this.gold,
    required this.goldBar,
    required this.onGold,
    required this.goldContainer,
    required this.success,
    required this.successContainer,
    required this.warmAccent,
    required this.onWarmAccent,
    required this.warmContainer,
    required this.danger,
    required this.dangerContainer,
    required this.textPrimary,
    required this.textSecondary,
    required this.dockBg,
    required this.dockBorder,
  });

  final Color canvas;
  final Color card;
  final Color cardTint;
  final Color border;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color teal;
  final Color tealContainer;
  final Color gold;
  final Color goldBar;
  final Color onGold;
  final Color goldContainer;
  final Color success;
  final Color successContainer;
  final Color warmAccent;
  final Color onWarmAccent;
  final Color warmContainer;
  final Color danger;
  final Color dangerContainer;
  final Color textPrimary;
  final Color textSecondary;
  final Color dockBg;
  final Color dockBorder;

  static const light = PocketColors(
    canvas: Color(0xFFF4F1EA), // warm editorial paper cream
    card: Color(0xFFFFFFFF),
    cardTint: Color(0xFFECE8DF), // tactile stone surface
    border: Color(0xFFE0DBD0),
    primary: Color(0xFF0A6B4A), // deep crisp emerald (~6.6:1 w/ white)
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDDF0E8),
    teal: Color(0xFF1D4ED8), // bold electric cobalt (~6.3:1 on white)
    tealContainer: Color(0xFFE3ECFD),
    gold: Color(0xFF7D5600), // rich honey gold text (~6.0:1 on white, ~5.4:1 on container)
    goldBar: Color(0xFFF2BE2C), // warm solar yellow fill for cushion, daily bar & gold buttons
    onGold: Color(0xFF1F1600), // deep carbon ink on solar gold (~10.8:1 WCAG AAA!)
    goldContainer: Color(0xFFFBF0CC),
    success: Color(0xFF0A6B4A),
    successContainer: Color(0xFFDDF0E8),
    warmAccent: Color(0xFFC2531A),
    onWarmAccent: Color(0xFFFFFFFF),
    warmContainer: Color(0xFFF7E7DC),
    danger: Color(0xFFB3261E),
    dangerContainer: Color(0xFFF9E4E2),
    textPrimary: Color(0xFF111113), // rich carbon ink (~17.1:1 on paper)
    textSecondary: Color(0xFF52504A), // warm slate (~7.2:1 on paper)
    dockBg: Color(0xFF151518), // bold dark floating dock on cream!
    dockBorder: Color(0xFF28282E),
  );

  static const dark = PocketColors(
    canvas: Color(0xFF09090B), // pure deep carbon obsidian
    card: Color(0xFF141418), // clean borderless tonal surface
    cardTint: Color(0xFF1E1E24), // subtle elevated pill
    border: Color(0xFF26262E),
    primary: Color(0xFF39E5A5), // crisp electric mint (~11.4:1 w/ #09090B!)
    onPrimary: Color(0xFF042216), // rich dark ink on electric mint (~10.5:1)
    primaryContainer: Color(0xFF0E2C22),
    teal: Color(0xFF72B8FF), // crisp sky-cobalt (~9.1:1 on card)
    tealContainer: Color(0xFF12263B),
    gold: Color(0xFFF5C84C), // warm solar yellow (~11.2:1 on card!)
    goldBar: Color(0xFFF5C84C),
    onGold: Color(0xFF241900), // crisp dark ink on yellow (~10.8:1)
    goldContainer: Color(0xFF2C230D),
    success: Color(0xFF39E5A5),
    successContainer: Color(0xFF0E2C22),
    warmAccent: Color(0xFFFFA95C),
    onWarmAccent: Color(0xFF261503),
    warmContainer: Color(0xFF312212),
    danger: Color(0xFFFF827A),
    dangerContainer: Color(0xFF331B1A),
    textPrimary: Color(0xFFF5F3EE), // warm chalk white (~16.5:1 on card)
    textSecondary: Color(0xFF9E9B93), // warm stone gray (~6.6:1 on card)
    dockBg: Color(0xFF1B1B21),
    dockBorder: Color(0xFF2D2D36),
  );

  @override
  PocketColors copyWith({
    Color? canvas,
    Color? card,
    Color? cardTint,
    Color? border,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? teal,
    Color? tealContainer,
    Color? gold,
    Color? goldBar,
    Color? onGold,
    Color? goldContainer,
    Color? success,
    Color? successContainer,
    Color? warmAccent,
    Color? onWarmAccent,
    Color? warmContainer,
    Color? danger,
    Color? dangerContainer,
    Color? textPrimary,
    Color? textSecondary,
    Color? dockBg,
    Color? dockBorder,
  }) {
    return PocketColors(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      cardTint: cardTint ?? this.cardTint,
      border: border ?? this.border,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      teal: teal ?? this.teal,
      tealContainer: tealContainer ?? this.tealContainer,
      gold: gold ?? this.gold,
      goldBar: goldBar ?? this.goldBar,
      onGold: onGold ?? this.onGold,
      goldContainer: goldContainer ?? this.goldContainer,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warmAccent: warmAccent ?? this.warmAccent,
      onWarmAccent: onWarmAccent ?? this.onWarmAccent,
      warmContainer: warmContainer ?? this.warmContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      dockBg: dockBg ?? this.dockBg,
      dockBorder: dockBorder ?? this.dockBorder,
    );
  }

  @override
  PocketColors lerp(ThemeExtension<PocketColors>? other, double t) {
    if (other is! PocketColors) return this;
    return PocketColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardTint: Color.lerp(cardTint, other.cardTint, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      tealContainer: Color.lerp(tealContainer, other.tealContainer, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldBar: Color.lerp(goldBar, other.goldBar, t)!,
      onGold: Color.lerp(onGold, other.onGold, t)!,
      goldContainer: Color.lerp(goldContainer, other.goldContainer, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      warmAccent: Color.lerp(warmAccent, other.warmAccent, t)!,
      onWarmAccent: Color.lerp(onWarmAccent, other.onWarmAccent, t)!,
      warmContainer: Color.lerp(warmContainer, other.warmContainer, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      dockBg: Color.lerp(dockBg, other.dockBg, t)!,
      dockBorder: Color.lerp(dockBorder, other.dockBorder, t)!,
    );
  }
}

extension PocketThemeContext on BuildContext {
  PocketColors get pocket =>
      Theme.of(this).extension<PocketColors>() ?? PocketColors.light;
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(Brightness.light, PocketColors.light);

  static ThemeData dark() => _build(Brightness.dark, PocketColors.dark);

  static ThemeData _build(Brightness brightness, PocketColors c) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primaryContainer,
      onPrimaryContainer: c.textPrimary,
      secondary: c.teal,
      onSecondary: brightness == Brightness.light
          ? Colors.white
          : const Color(0xFF061626),
      secondaryContainer: c.tealContainer,
      onSecondaryContainer: c.textPrimary,
      tertiary: c.warmAccent,
      onTertiary: c.onWarmAccent,
      tertiaryContainer: c.warmContainer,
      onTertiaryContainer: c.textPrimary,
      error: c.danger,
      onError: Colors.white,
      surface: c.card,
      onSurface: c.textPrimary,
      surfaceContainerHighest: c.cardTint,
      onSurfaceVariant: c.textSecondary,
      outline: c.border,
      outlineVariant: c.border,
    );

    final baseText = brightness == Brightness.light
        ? ThemeData.light().textTheme
        : ThemeData.dark().textTheme;

    final textTheme = baseText
        .copyWith(
          displayMedium: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.0,
            height: 1.08,
            color: c.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          displaySmall: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
            height: 1.12,
            color: c.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          headlineMedium: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: c.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          headlineSmall: TextStyle(
            fontSize: 18.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: c.textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
            color: c.textPrimary,
          ),
          titleMedium: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            height: 1.38,
            color: c.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            height: 1.4,
            color: c.textSecondary,
          ),
          bodySmall: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            height: 1.35,
            color: c.textSecondary,
          ),
          labelLarge: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
          labelMedium: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
            color: c.textSecondary,
          ),
        )
        .apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.canvas,
      textTheme: textTheme,
      extensions: [c],
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: c.canvas,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 16,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          color: c.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.cardTint,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.primary, width: 1.8),
        ),
        labelStyle: TextStyle(fontSize: 14.5, color: c.textSecondary),
        hintStyle: TextStyle(fontSize: 14.5, color: c.textSecondary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: c.cardTint,
          foregroundColor: c.textPrimary,
          minimumSize: const Size(48, 50),
          side: BorderSide.none,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.cardTint,
        selectedColor: c.primaryContainer,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.dockBg,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
