import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'brand_colors.dart';

class AppTheme {
  const AppTheme._();

  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 16;
  static const double spacingLg = 24;
  static const double radius = 12;
  static const double radiusLg = 16;

  /// أقل مقاس لأي حاجة بتتلمس على الكاشير (أكبر من 44 بتاعة Apple).
  static const double touchTarget = 56;

  static ThemeData get light => _build(Brightness.light, BrandColors.day);
  static ThemeData get dark => _build(Brightness.dark, BrandColors.night);

  /// خط العناوين والأرقام.
  static TextStyle display(TextStyle? base) =>
      GoogleFonts.alexandria(textStyle: base);

  static ThemeData _build(Brightness brightness, BrandColors c) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.accent,
      onSecondary: c.onPrimary,
      tertiary: c.accentText,
      onTertiary: c.surface,
      error: c.error,
      onError: c.surface,
      errorContainer: c.error.withValues(alpha: 0.18),
      onErrorContainer: c.text,
      surface: c.surface,
      onSurface: c.text,
      onSurfaceVariant: c.muted,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.background,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surface,
      surfaceContainerHighest: c.border,
      outline: c.border,
      outlineVariant: c.border,
      inverseSurface: c.bar,
      onInverseSurface: c.onBar,
      shadow: c.bar,
      scrim: c.bar,
    );

    // IBM Plex Sans Arabic للنص، Alexandria للعناوين.
    final body = GoogleFonts.ibmPlexSansArabicTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ).apply(bodyColor: c.text, displayColor: c.text);
    final textTheme = body.copyWith(
      displayLarge: display(body.displayLarge),
      displayMedium: display(body.displayMedium),
      displaySmall: display(body.displaySmall),
      headlineLarge: display(body.headlineLarge),
      headlineMedium: display(body.headlineMedium),
      headlineSmall: display(body.headlineSmall),
      titleLarge: display(body.titleLarge),
      titleMedium: display(body.titleMedium),
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );

    return ThemeData(
      brightness: brightness,
      dialogTheme: DialogThemeData(barrierColor: c.bar.withValues(alpha: 0.55)),
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      textTheme: textTheme,
      extensions: [c],
      dividerTheme: DividerThemeData(color: c.border, space: 1),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: c.border),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.bar,
        foregroundColor: c.onBar,
        elevation: 0,
        titleTextStyle: display(
          textTheme.titleLarge,
        ).copyWith(color: c.onBar, fontWeight: FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius)),
        filled: true,
        fillColor: c.surface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          shape: shape,
          textStyle: display(textTheme.titleMedium),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          foregroundColor: c.text,
          side: BorderSide(color: c.border),
          shape: shape,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        // ستارة بلون الشريط بدل الأسود الافتراضي
        modalBarrierColor: c.bar.withValues(alpha: 0.55),
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 560),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.bar,
        contentTextStyle: TextStyle(color: c.onBar),
        behavior: SnackBarBehavior.floating,
        // عرض محدود عشان ميغطيش زرار الدفع
        width: 520,
      ),
    );
  }
}
