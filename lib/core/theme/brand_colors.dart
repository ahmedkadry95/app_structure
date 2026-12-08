import 'package:flutter/material.dart';

/// ألوان البراند — منقولة حرفياً من `branding/theme/eesal-tokens.json`.
///
/// "نهار هادي" للفاتح و"ليل هادي" للغامق. ممنوع أبيض صافي أو أسود صافي.
@immutable
class BrandColors extends ThemeExtension<BrandColors> {
  final Color primary;
  final Color onPrimary;
  final Color primaryText;
  final Color bar;
  final Color onBar;
  final Color accent;
  final Color accentText;
  final Color background;
  final Color surface;
  final Color text;
  final Color muted;
  final Color border;
  final Color success;
  final Color error;

  const BrandColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryText,
    required this.bar,
    required this.onBar,
    required this.accent,
    required this.accentText,
    required this.background,
    required this.surface,
    required this.text,
    required this.muted,
    required this.border,
    required this.success,
    required this.error,
  });

  /// نهار هادي
  static const day = BrandColors(
    primary: Color(0xFFD08A5C),
    onPrimary: Color(0xFF1C1F24),
    primaryText: Color(0xFF9A5B30),
    bar: Color(0xFF2A2E35),
    onBar: Color(0xFFEEF0F2),
    accent: Color(0xFF8FB8A8),
    accentText: Color(0xFF4E7D6C),
    background: Color(0xFFF5F3EF),
    surface: Color(0xFFFCFBF9),
    text: Color(0xFF2A2E35),
    muted: Color(0xFF6B717B),
    border: Color(0xFFE5E1DB),
    success: Color(0xFF4F8A6B),
    error: Color(0xFFB85C5C),
  );

  /// ليل هادي
  static const night = BrandColors(
    primary: Color(0xFFE0A57A),
    onPrimary: Color(0xFF1C1F24),
    primaryText: Color(0xFFE0A57A),
    bar: Color(0xFF171A1E),
    onBar: Color(0xFFD8DCE1),
    accent: Color(0xFF8FB8A8),
    accentText: Color(0xFF8FB8A8),
    background: Color(0xFF1C1F24),
    surface: Color(0xFF252A31),
    text: Color(0xFFD8DCE1),
    muted: Color(0xFF8C939D),
    border: Color(0xFF323840),
    success: Color(0xFF7DB894),
    error: Color(0xFFE08A8A),
  );

  @override
  BrandColors copyWith() => this;

  @override
  BrandColors lerp(ThemeExtension<BrandColors>? other, double t) {
    if (other is! BrandColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return BrandColors(
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      primaryText: l(primaryText, other.primaryText),
      bar: l(bar, other.bar),
      onBar: l(onBar, other.onBar),
      accent: l(accent, other.accent),
      accentText: l(accentText, other.accentText),
      background: l(background, other.background),
      surface: l(surface, other.surface),
      text: l(text, other.text),
      muted: l(muted, other.muted),
      border: l(border, other.border),
      success: l(success, other.success),
      error: l(error, other.error),
    );
  }
}

extension BrandColorsX on BuildContext {
  BrandColors get brand => Theme.of(this).extension<BrandColors>()!;
}
