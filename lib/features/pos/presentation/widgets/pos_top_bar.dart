import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/config/app_brand.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/locale/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/widgets/theme_button.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import 'held_orders_sheet.dart';

/// الشريط اللي فوق: الشعار، الطلبات المعلّقة، اللغة، نهار/ليل.
class PosTopBar extends StatelessWidget {
  const PosTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.brand;

    return Material(
      color: c.bar,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
            child: Row(
              children: [
                // على الشريط الغامق بنستخدم نسخة الليل من الشعار في الوضعين
                SvgPicture.asset(AppBrand.markDark, width: 36, height: 36),
                const SizedBox(width: AppTheme.spacingSm),
                Text(
                  AppBrand.name,
                  // الشعار عربي بس — مش بيتغير مع اللغة
                  textDirection: TextDirection.rtl,
                  style: AppTheme.display(
                    Theme.of(context).textTheme.titleLarge,
                  ).copyWith(color: c.onBar, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                const _HeldOrdersButton(),
                const SizedBox(width: AppTheme.spacingXs),
                const _LanguageToggle(),
                const SizedBox(width: AppTheme.spacingXs),
                ThemeButton(color: c.onBar),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeldOrdersButton extends StatelessWidget {
  const _HeldOrdersButton();

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    return BlocSelector<OrderCubit, OrderState, int>(
      selector: (s) => s.held.length,
      builder: (context, count) => TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: c.onBar,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
        ),
        onPressed: () => showHeldOrdersSheet(context),
        icon: Badge(
          isLabelVisible: count > 0,
          backgroundColor: c.primary,
          textColor: c.onPrimary,
          label: Text('$count'),
          child: const Icon(Icons.pause_circle_outline),
        ),
        label: Text(context.l10n.posHeldOrders),
      ),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) => TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: c.onBar,
          minimumSize: const Size(0, 52),
        ),
        onPressed: () => context.read<LocaleCubit>().toggle(),
        icon: const Icon(Icons.language, size: 22),
        // بنعرض اللغة اللي هيروحلها
        label: Text(locale.languageCode == 'ar' ? 'English' : 'العربية'),
      ),
    );
  }
}
