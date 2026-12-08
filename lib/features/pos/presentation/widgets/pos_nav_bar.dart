import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/config/app_brand.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/locale/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';

enum PosTab { pos, tables, orders }

/// الشريط اللي فوق: القائمة، الشعار، والتبويبات.
class PosNavBar extends StatelessWidget {
  final PosTab tab;
  final ValueChanged<PosTab> onTab;

  const PosNavBar({super.key, required this.tab, required this.onTab});

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final l = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // على الـ iPad mini بالطول (744) مفيش مكان للاسم جنب التبويبات
    final compact = MediaQuery.sizeOf(context).width < 860;
    return Material(
      color: c.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.border)),
        ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: 68,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingSm,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l.navMenu,
                    constraints: const BoxConstraints.tightFor(
                      width: 52,
                      height: 52,
                    ),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                    icon: Icon(Icons.menu, color: c.text),
                  ),
                  const SizedBox(width: AppTheme.spacingXs),
                  SvgPicture.asset(
                    isDark ? AppBrand.markDark : AppBrand.markLight,
                    width: 34,
                    height: 34,
                  ),
                  if (!compact) ...[
                    const SizedBox(width: AppTheme.spacingSm),
                    Text(
                      AppBrand.name,
                      // الشعار عربي بس — مش بيتغير مع اللغة
                      textDirection: TextDirection.rtl,
                      style: AppTheme.display(
                        Theme.of(context).textTheme.titleLarge,
                      ).copyWith(color: c.text, fontWeight: FontWeight.w700),
                    ),
                  ],
                  const Spacer(),
                  BlocSelector<OrderCubit, OrderState, int>(
                    selector: (s) => s.held.length,
                    builder: (context, held) =>
                        _TabPills(tab: tab, onTab: onTab, heldCount: held),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabPills extends StatelessWidget {
  final PosTab tab;
  final ValueChanged<PosTab> onTab;
  final int heldCount;

  const _TabPills({
    required this.tab,
    required this.onTab,
    required this.heldCount,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final l = context.l10n;
    final items = [
      (PosTab.pos, Icons.point_of_sale_outlined, l.navPos, 0),
      (PosTab.tables, Icons.table_restaurant_outlined, l.navTables, 0),
      (PosTab.orders, Icons.receipt_long_outlined, l.navOrders, heldCount),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (value, icon, label, badge) in items)
            _Pill(
              icon: icon,
              label: label,
              badge: badge,
              selected: value == tab,
              onTap: () => onTab(value),
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  final int badge;
  final bool selected;
  final VoidCallback onTap;

  const _Pill({
    required this.icon,
    required this.label,
    required this.badge,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final fg = selected ? c.onPrimary : c.text;
    return Material(
      color: selected ? c.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        onTap: onTap,
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: badge > 0,
                backgroundColor: selected ? c.bar : c.primary,
                textColor: selected ? c.onBar : c.onPrimary,
                label: Text('$badge'),
                child: Icon(icon, size: 20, color: fg),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// القائمة الجانبية: المظهر واللغة.
class PosDrawer extends StatelessWidget {
  const PosDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mode = context.watch<ThemeCubit>().state;
    final locale = context.watch<LocaleCubit>().state;

    return Drawer(
      backgroundColor: c.surface,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          children: [
            Row(
              children: [
                SvgPicture.asset(
                  isDark ? AppBrand.markDark : AppBrand.markLight,
                  width: 44,
                  height: 44,
                ),
                const SizedBox(width: AppTheme.spacingSm + 4),
                Text(
                  AppBrand.name,
                  textDirection: TextDirection.rtl,
                  style: AppTheme.display(
                    t.headlineSmall,
                  ).copyWith(color: c.text, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingLg),
            Text(
              l.navAppearance,
              style: t.titleSmall?.copyWith(color: c.muted),
            ),
            const SizedBox(height: AppTheme.spacingSm),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode_outlined),
                  label: Text(l.themeDay),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_outlined),
                  label: Text(l.themeNight),
                ),
              ],
              selected: {
                mode == ThemeMode.dark ? ThemeMode.dark : ThemeMode.light,
              },
              onSelectionChanged: (s) =>
                  context.read<ThemeCubit>().setMode(s.first),
            ),
            const SizedBox(height: AppTheme.spacingLg),
            Text(l.navLanguage, style: t.titleSmall?.copyWith(color: c.muted)),
            const SizedBox(height: AppTheme.spacingSm),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'ar', label: Text('العربية')),
                ButtonSegment(value: 'en', label: Text('English')),
              ],
              selected: {locale.languageCode},
              onSelectionChanged: (s) =>
                  context.read<LocaleCubit>().setLocale(Locale(s.first)),
            ),
          ],
        ),
      ),
    );
  }
}
