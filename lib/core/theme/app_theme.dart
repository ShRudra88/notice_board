import 'package:flutter/material.dart';

/// Theme-backed spacing scale so widgets never hardcode arbitrary spacing values.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  final double xxs;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusPill;

  const AppSpacing({
    this.xxs = 4,
    this.xs = 6,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.xxl = 32,
    this.radiusSm = 10,
    this.radiusMd = 12,
    this.radiusLg = 16,
    this.radiusPill = 24,
  });

  @override
  AppSpacing copyWith({
    double? xxs,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusPill,
  }) {
    return AppSpacing(
      xxs: xxs ?? this.xxs,
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
      radiusPill: radiusPill ?? this.radiusPill,
    );
  }

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) return this;
    return this;
  }
}

/// Semantic colors derived from the brief palette (#0891B2, #E6F6FA, #0F2530, #E5484D).
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color unreadSurface;
  final Color readSurface;
  final Color pinAccent;
  final Color successAccent;
  final Color categoryClasses;
  final Color categoryExams;
  final Color categoryGeneral;
  final Color categoryEvents;
  final Color categoryEmergency;
  final Color snackbarSurface;
  final Color snackbarAction;
  final Color skeletonBase;
  final Color skeletonHighlight;

  const AppSemanticColors({
    required this.unreadSurface,
    required this.readSurface,
    required this.pinAccent,
    required this.successAccent,
    required this.categoryClasses,
    required this.categoryExams,
    required this.categoryGeneral,
    required this.categoryEvents,
    required this.categoryEmergency,
    required this.snackbarSurface,
    required this.snackbarAction,
    required this.skeletonBase,
    required this.skeletonHighlight,
  });

  static const light = AppSemanticColors(
    unreadSurface: Color(0xFFE6F6FA),
    readSurface: Color(0xFFFFFFFF),
    pinAccent: Color(0xFFD97706),
    successAccent: Color(0xFF059669),
    categoryClasses: Color(0xFF0284C7),
    categoryExams: Color(0xFF7C3AED),
    categoryGeneral: Color(0xFF059669),
    categoryEvents: Color(0xFFD97706),
    categoryEmergency: Color(0xFFE5484D),
    snackbarSurface: Color(0xFF0F2530),
    snackbarAction: Color(0xFF38BDF8),
    skeletonBase: Color(0xFFE2E8F0),
    skeletonHighlight: Color(0xFFF1F5F9),
  );

  static const dark = AppSemanticColors(
    unreadSurface: Color(0xFF133342),
    readSurface: Color(0xFF162D3A),
    pinAccent: Color(0xFFF59E0B),
    successAccent: Color(0xFF34D399),
    categoryClasses: Color(0xFF38BDF8),
    categoryExams: Color(0xFFA78BFA),
    categoryGeneral: Color(0xFF34D399),
    categoryEvents: Color(0xFFFBBF24),
    categoryEmergency: Color(0xFFF87171),
    snackbarSurface: Color(0xFF1E3A4A),
    snackbarAction: Color(0xFF67E8F9),
    skeletonBase: Color(0xFF1F3B4D),
    skeletonHighlight: Color(0xFF284B61),
  );

  @override
  AppSemanticColors copyWith({
    Color? unreadSurface,
    Color? readSurface,
    Color? pinAccent,
    Color? successAccent,
    Color? categoryClasses,
    Color? categoryExams,
    Color? categoryGeneral,
    Color? categoryEvents,
    Color? categoryEmergency,
    Color? snackbarSurface,
    Color? snackbarAction,
    Color? skeletonBase,
    Color? skeletonHighlight,
  }) {
    return AppSemanticColors(
      unreadSurface: unreadSurface ?? this.unreadSurface,
      readSurface: readSurface ?? this.readSurface,
      pinAccent: pinAccent ?? this.pinAccent,
      successAccent: successAccent ?? this.successAccent,
      categoryClasses: categoryClasses ?? this.categoryClasses,
      categoryExams: categoryExams ?? this.categoryExams,
      categoryGeneral: categoryGeneral ?? this.categoryGeneral,
      categoryEvents: categoryEvents ?? this.categoryEvents,
      categoryEmergency: categoryEmergency ?? this.categoryEmergency,
      snackbarSurface: snackbarSurface ?? this.snackbarSurface,
      snackbarAction: snackbarAction ?? this.snackbarAction,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      unreadSurface: Color.lerp(unreadSurface, other.unreadSurface, t)!,
      readSurface: Color.lerp(readSurface, other.readSurface, t)!,
      pinAccent: Color.lerp(pinAccent, other.pinAccent, t)!,
      successAccent: Color.lerp(successAccent, other.successAccent, t)!,
      categoryClasses: Color.lerp(categoryClasses, other.categoryClasses, t)!,
      categoryExams: Color.lerp(categoryExams, other.categoryExams, t)!,
      categoryGeneral: Color.lerp(categoryGeneral, other.categoryGeneral, t)!,
      categoryEvents: Color.lerp(categoryEvents, other.categoryEvents, t)!,
      categoryEmergency: Color.lerp(
        categoryEmergency,
        other.categoryEmergency,
        t,
      )!,
      snackbarSurface: Color.lerp(snackbarSurface, other.snackbarSurface, t)!,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
    );
  }
}

class AppTheme {
  static const Color primaryTeal = Color(0xFF0891B2);
  static const Color lightTint = Color(0xFFE6F6FA);
  static const Color darkInk = Color(0xFF0F2530);
  static const Color errorRed = Color(0xFFE5484D);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryTeal,
      brightness: Brightness.light,
      primary: primaryTeal,
      onPrimary: Colors.white,
      primaryContainer: lightTint,
      onPrimaryContainer: darkInk,
      surface: const Color(0xFFF8FAFC),
      onSurface: darkInk,
      surfaceContainerHighest: lightTint,
      error: errorRed,
      onError: Colors.white,
    );

    const spacing = AppSpacing();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      cardColor: AppSemanticColors.light.readSurface,
      dividerColor: darkInk.withAlpha(28),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppSemanticColors.light.readSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radiusLg),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppSemanticColors.light.snackbarSurface,
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: AppSemanticColors.light.snackbarAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radiusMd),
        ),
      ),
      extensions: const [
        spacing,
        AppSemanticColors.light,
      ],
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryTeal,
      brightness: Brightness.dark,
      primary: const Color(0xFF22D3EE),
      onPrimary: darkInk,
      primaryContainer: const Color(0xFF133342),
      onPrimaryContainer: lightTint,
      surface: darkInk,
      onSurface: const Color(0xFFF1F5F9),
      surfaceContainerHighest: const Color(0xFF1B3646),
      error: errorRed,
      onError: Colors.white,
    );

    const spacing = AppSpacing();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkInk,
      cardColor: AppSemanticColors.dark.readSurface,
      dividerColor: Colors.white.withAlpha(28),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppSemanticColors.dark.readSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radiusLg),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppSemanticColors.dark.snackbarSurface,
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: AppSemanticColors.dark.snackbarAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radiusMd),
        ),
      ),
      extensions: const [
        spacing,
        AppSemanticColors.dark,
      ],
    );
  }
}

extension AppThemeContextX on BuildContext {
  AppSpacing get spacing =>
      Theme.of(this).extension<AppSpacing>() ?? const AppSpacing();

  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppSemanticColors.dark
          : AppSemanticColors.light);
}
