import 'package:material_ui/material_ui.dart';

/// Classic, understated fintech color tokens inspired by Wise, Mercury & Apple Wallet.
/// Quiet neutrals occupy ~90% of each screen; color is reserved strictly for key states.
/// All text/action pairs maintain WCAG AA contrast (>= 4.5:1).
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
    canvas: Color(0xFFF6F7F9), // quiet classic light gray-blue
    card: Color(0xFFFFFFFF),
    cardTint: Color(0xFFF0F3F6), // ultra-soft neutral fill
    border: Color(0xFFE3E8EE), // crisp hairline divider
    primary: Color(0xFF164B68), // classic deep slate-blue (~9.1:1 on white)
    primaryContainer: Color(0xFFE8F0F5),
    teal: Color(0xFF1F696B), // muted calm slate-teal (~6.2:1 on white)
    tealContainer: Color(0xFFE7F2F2),
    success: Color(0xFF1C6B4E), // restrained classic forest green (~6.4:1 on white)
    successContainer: Color(0xFFE6F3EE),
    warmAccent: Color(0xFFA6541D), // subdued terracotta accent (~5.1:1 w/ white)
    onWarmAccent: Color(0xFFFFFFFF),
    warmContainer: Color(0xFFF7EFE9),
    danger: Color(0xFF9F322A), // muted crimson (~6.5:1 on white)
    dangerContainer: Color(0xFFF9ECEA),
    textPrimary: Color(0xFF141A21), // soft graphite ink (~17.5:1 on white)
    textSecondary: Color(0xFF546170), // classic slate gray (~6.2:1 on white)
    heroGradientStart: Color(0xFF164B68),
    heroGradientMid: Color(0xFF1A5A6B),
    heroGradientEnd: Color(0xFF1F696B),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xFFDDE9EE),
  );

  static const dark = PocketColors(
    canvas: Color(0xFF0E1318), // calm charcoal slate
    card: Color(0xFF161D25),
    cardTint: Color(0xFF1F2833),
    border: Color(0xFF283340),
    primary: Color(0xFF7BBCE0), // soft confident sky-slate (~7.8:1 on card)
    primaryContainer: Color(0xFF1C2D3A),
    teal: Color(0xFF69C5C3), // calm muted aqua (~8.1:1 on card)
    tealContainer: Color(0xFF192E30),
    success: Color(0xFF69CE9E), // soft sage green (~8.6:1 on card)
    successContainer: Color(0xFF183026),
    warmAccent: Color(0xFFE59D67), // soft warm sand (~7.5:1 w/ dark ink)
    onWarmAccent: Color(0xFF1D1107),
    warmContainer: Color(0xFF332418),
    danger: Color(0xFFE58D84), // muted coral (~6.5:1 on card)
    dangerContainer: Color(0xFF361F1E),
    textPrimary: Color(0xFFEDF1F5), // soft crisp white (~14.7:1 on card)
    textSecondary: Color(0xFF9AA7B5), // calm gray (~6.6:1 on card)
    heroGradientStart: Color(0xFF161D25),
    heroGradientMid: Color(0xFF161D25),
    heroGradientEnd: Color(0xFF161D25),
    onHero: Color(0xFFEDF1F5),
    onHeroMuted: Color(0xFF9AA7B5),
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
          : const Color(0xFF0A1924),
      primaryContainer: c.primaryContainer,
      onPrimaryContainer: c.textPrimary,
      secondary: c.teal,
      onSecondary: brightness == Brightness.light
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF091B1B),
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

    // Classic, balanced mobile banking scale (calm & comfortable, not oversized).
    final textTheme = baseText
        .copyWith(
          displaySmall: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: c.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          headlineMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: c.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          headlineSmall: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: c.textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w500,
            height: 1.4,
            color: c.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w400,
            height: 1.45,
            color: c.textSecondary,
          ),
          bodySmall: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            height: 1.35,
            color: c.textSecondary,
          ),
          labelLarge: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          ),
          labelMedium: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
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
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: c.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.border, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.primaryContainer,
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? c.primary : c.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? c.primary : c.textSecondary,
            size: 22,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.cardTint,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.primary, width: 1.5),
        ),
        labelStyle: TextStyle(fontSize: 14.5, color: c.textSecondary),
        hintStyle: TextStyle(fontSize: 14.5, color: c.textSecondary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 46),
          side: BorderSide(color: c.border, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.cardTint,
        selectedColor: c.primaryContainer,
        side: BorderSide(color: c.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: c.textPrimary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.light
            ? const Color(0xFF1A2430)
            : const Color(0xFF23303E),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
