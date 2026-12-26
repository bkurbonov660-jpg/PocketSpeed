import 'package:material_ui/material_ui.dart';

/// Semantic cool-toned fintech color tokens (WCAG AA >= 4.5:1 verified).
@immutable
class PocketColors extends ThemeExtension<PocketColors> {
  const PocketColors({
    required this.canvas,
    required this.card,
    required this.cardTint,
    required this.border,
    required this.primary,
    required this.primaryContainer,
    required this.teal,
    required this.tealContainer,
    required this.success,
    required this.successContainer,
    required this.warmAccent,
    required this.onWarmAccent,
    required this.warmContainer,
    required this.danger,
    required this.dangerContainer,
    required this.textPrimary,
    required this.textSecondary,
    required this.heroGradientStart,
    required this.heroGradientMid,
    required this.heroGradientEnd,
    required this.onHero,
    required this.onHeroMuted,
  });

  final Color canvas;
  final Color card;
  final Color cardTint;
  final Color border;
  final Color primary;
  final Color primaryContainer;
  final Color teal;
  final Color tealContainer;
  final Color success;
  final Color successContainer;
  final Color warmAccent;
  final Color onWarmAccent;
  final Color warmContainer;
  final Color danger;
  final Color dangerContainer;
  final Color textPrimary;
  final Color textSecondary;
  final Color heroGradientStart;
  final Color heroGradientMid;
  final Color heroGradientEnd;
  final Color onHero;
  final Color onHeroMuted;

  static const light = PocketColors(
    canvas: Color(0xFFF2F7FA),
    card: Color(0xFFFFFFFF),
    cardTint: Color(0xFFE7F1F6),
    border: Color(0xFFD2E2EC),
    primary: Color(0xFF0B5A87), // ~7.1:1 on white
    primaryContainer: Color(0xFFD9EEF9),
    teal: Color(0xFF087570), // ~5.4:1 on white
    tealContainer: Color(0xFFD4F2EF),
    success: Color(0xFF107550), // ~5.6:1 on white
    successContainer: Color(0xFFD4F2E4),
    warmAccent: Color(0xFFB84E0E), // ~5.1:1 with white text
    onWarmAccent: Color(0xFFFFFFFF),
    warmContainer: Color(0xFFFFEBD9),
    danger: Color(0xFFB02A1E), // ~6.4:1 on white
    dangerContainer: Color(0xFFFDE4E1),
    textPrimary: Color(0xFF0C2233), // ~15.8:1 on white
    textSecondary: Color(0xFF395468), // ~7.6:1 on white
    heroGradientStart: Color(0xFF084B73),
    heroGradientMid: Color(0xFF0A6E78),
    heroGradientEnd: Color(0xFF0E8068),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xFFE0F4F5),
  );

  static const dark = PocketColors(
    canvas: Color(0xFF091520),
    card: Color(0xFF122333),
    cardTint: Color(0xFF183044),
    border: Color(0xFF244058),
    primary: Color(0xFF64C0F2), // ~7.4:1 on card
    primaryContainer: Color(0xFF143C59),
    teal: Color(0xFF42D6CE), // ~8.9:1 on card
    tealContainer: Color(0xFF103F43),
    success: Color(0xFF54DE9F), // ~9.2:1 on card
    successContainer: Color(0xFF124031),
    warmAccent: Color(0xFFF7A156), // ~7.9:1 with dark text
    onWarmAccent: Color(0xFF1F1004),
    warmContainer: Color(0xFF422811),
    danger: Color(0xFFFF867A), // ~6.7:1 on card
    dangerContainer: Color(0xFF471C19),
    textPrimary: Color(0xFFEEF6FB), // ~14.7:1 on card
    textSecondary: Color(0xFFAEC5D6), // ~8.2:1 on card
    heroGradientStart: Color(0xFF0B3F61),
    heroGradientMid: Color(0xFF0A5C66),
    heroGradientEnd: Color(0xFF0C6B57),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xFFD9F3F4),
  );

  @override
  PocketColors copyWith({
    Color? canvas,
    Color? card,
    Color? cardTint,
    Color? border,
    Color? primary,
    Color? primaryContainer,
    Color? teal,
    Color? tealContainer,
    Color? success,
    Color? successContainer,
    Color? warmAccent,
    Color? onWarmAccent,
    Color? warmContainer,
    Color? danger,
    Color? dangerContainer,
    Color? textPrimary,
    Color? textSecondary,
    Color? heroGradientStart,
    Color? heroGradientMid,
    Color? heroGradientEnd,
    Color? onHero,
    Color? onHeroMuted,
  }) {
    return PocketColors(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      cardTint: cardTint ?? this.cardTint,
      border: border ?? this.border,
      primary: primary ?? this.primary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      teal: teal ?? this.teal,
      tealContainer: tealContainer ?? this.tealContainer,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warmAccent: warmAccent ?? this.warmAccent,
      onWarmAccent: onWarmAccent ?? this.onWarmAccent,
      warmContainer: warmContainer ?? this.warmContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      heroGradientStart: heroGradientStart ?? this.heroGradientStart,
      heroGradientMid: heroGradientMid ?? this.heroGradientMid,
      heroGradientEnd: heroGradientEnd ?? this.heroGradientEnd,
      onHero: onHero ?? this.onHero,
      onHeroMuted: onHeroMuted ?? this.onHeroMuted,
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
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      tealContainer: Color.lerp(tealContainer, other.tealContainer, t)!,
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
      heroGradientStart:
          Color.lerp(heroGradientStart, other.heroGradientStart, t)!,
      heroGradientMid: Color.lerp(heroGradientMid, other.heroGradientMid, t)!,
      heroGradientEnd: Color.lerp(heroGradientEnd, other.heroGradientEnd, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      onHeroMuted: Color.lerp(onHeroMuted, other.onHeroMuted, t)!,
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
      onPrimary: brightness == Brightness.light
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF061A28),
      primaryContainer: c.primaryContainer,
      onPrimaryContainer: c.textPrimary,
      secondary: c.teal,
      onSecondary: brightness == Brightness.light
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF041D1D),
      secondaryContainer: c.tealContainer,
      onSecondaryContainer: c.textPrimary,
      tertiary: c.warmAccent,
      onTertiary: c.onWarmAccent,
      tertiaryContainer: c.warmContainer,
      onTertiaryContainer: c.textPrimary,
      error: c.danger,
      onError: brightness == Brightness.light
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF280B09),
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

    // Large, readable typography (>= 16sp body) with tabular figures for financial data.
    final textTheme = baseText
        .copyWith(
          displaySmall: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            color: c.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          headlineMedium: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: c.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          headlineSmall: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: c.textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
          titleMedium: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: c.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.4,
            color: c.textSecondary,
          ),
          bodySmall: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.35,
            color: c.textSecondary,
          ),
          labelLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
          labelMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: c.textSecondary,
          ),
        )
        .apply(
          bodyColor: c.textPrimary,
          displayColor: c.textPrimary,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.canvas,
      textTheme: textTheme,
      extensions: [c],
      appBarTheme: AppBarTheme(
        backgroundColor: c.canvas,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: c.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: c.border, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.primaryContainer,
        height: 74,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? c.primary : c.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? c.primary : c.textSecondary,
            size: 26,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.cardTint,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.primary, width: 2),
        ),
        labelStyle: TextStyle(fontSize: 16, color: c.textSecondary),
        hintStyle: TextStyle(fontSize: 16, color: c.textSecondary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          side: BorderSide(color: c.border, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.light
            ? const Color(0xFF0C2B40)
            : const Color(0xFF1D3E56),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
