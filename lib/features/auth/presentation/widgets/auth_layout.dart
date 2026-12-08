import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/config/app_brand.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/widgets/language_button.dart';

/// الشكل المشترك لشاشات ما قبل البيع (كود الشركة، الدخول، تغيير كلمة
/// المرور): لوحة البراند على جنب لما العرض ≥ 900، والفورم على الجنب التاني،
/// وزرار اللغة فوق.
class AuthLayout extends StatelessWidget {
  final Widget child;

  const AuthLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final form = Stack(
      children: [
        const PositionedDirectional(
          top: AppTheme.spacingMd,
          end: AppTheme.spacingMd,
          child: LanguageButton(),
        ),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: child,
            ),
          ),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= 900) {
          return Row(
            children: [
              const Expanded(flex: 5, child: AuthBrandPanel()),
              Expanded(flex: 6, child: SafeArea(child: form)),
            ],
          );
        }
        return SafeArea(child: form);
      },
    );
  }
}

/// الشعار والعنوان والسطر اللي تحته — أول الفورم في كل شاشة.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SvgPicture.asset(
            isDark ? AppBrand.markDark : AppBrand.markLight,
            width: 56,
            height: 56,
          ),
        ),
        const SizedBox(height: AppTheme.spacingLg),
        Text(
          title,
          style: AppTheme.display(
            t.headlineMedium,
          ).copyWith(color: c.text, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppTheme.spacingXs),
        Text(subtitle, style: t.bodyLarge?.copyWith(color: c.muted)),
        const SizedBox(height: AppTheme.spacingLg),
      ],
    );
  }
}

/// الزرار الأساسي: بيقفل ويلف وقت التحميل.
class AuthSubmitButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, AppTheme.touchTarget),
    ),
    onPressed: isLoading ? null : onPressed,
    child: isLoading
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label),
  );
}

/// لوحة البراند: الشعار والاسم وأهم المميزات، على لون الشريط الغامق.
class AuthBrandPanel extends StatelessWidget {
  const AuthBrandPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final features = [
      (Icons.restaurant_menu_outlined, l.loginFeatureMenu),
      (Icons.payments_outlined, l.loginFeaturePayments),
      (Icons.people_outline, l.loginFeatureCustomers),
    ];
    return ColoredBox(
      color: c.bar,
      child: Stack(
        children: [
          // خطوط الإيصال كزخرفة هادية في الخلفية
          PositionedDirectional(
            bottom: -40,
            end: -30,
            child: Opacity(
              opacity: 0.08,
              child: SvgPicture.asset(AppBrand.markDark, width: 360),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingLg * 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(AppBrand.markDark, width: 44),
                      const SizedBox(width: AppTheme.spacingSm + 4),
                      Text(
                        AppBrand.name,
                        textDirection: TextDirection.rtl,
                        style: AppTheme.display(
                          t.headlineSmall,
                        ).copyWith(color: c.onBar, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    l.loginTagline,
                    style: AppTheme.display(t.headlineMedium).copyWith(
                      color: c.onBar,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingLg),
                  for (final (icon, text) in features)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppTheme.spacingSm + 4,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: c.primary.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radius,
                              ),
                            ),
                            child: Icon(icon, color: c.primary, size: 22),
                          ),
                          const SizedBox(width: AppTheme.spacingSm + 4),
                          Expanded(
                            child: Text(
                              text,
                              style: t.bodyLarge?.copyWith(
                                color: c.onBar.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
