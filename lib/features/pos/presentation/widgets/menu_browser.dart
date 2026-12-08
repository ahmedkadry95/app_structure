import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/failure_l10n.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../cubit/menu_cubit.dart';
import '../cubit/menu_state.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import 'money.dart';
import 'pos_common.dart';
import 'pos_icons.dart';

/// المنيو: بحث، شبكة الأقسام، وبعدين أصناف القسم.
class MenuBrowser extends StatelessWidget {
  /// لما الكاشير يدوس على صنف (بيضيفه أو بيفتح التفاصيل).
  final ValueChanged<Product> onProductTap;

  /// ضغطة طويلة = افتح التفاصيل دايماً (ملاحظات، كمية).
  final ValueChanged<Product> onProductLongPress;

  const MenuBrowser({
    super.key,
    required this.onProductTap,
    required this.onProductLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MenuCubit, MenuState>(
      builder: (context, state) => switch (state) {
        MenuLoading() => const Center(child: CircularProgressIndicator()),
        MenuError(:final failure) => _MenuErrorView(
          message: failure.localize(context),
        ),
        MenuLoaded() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppTheme.spacingMd,
                AppTheme.spacingMd,
                AppTheme.spacingMd,
                AppTheme.spacingSm,
              ),
              child: _SearchField(),
            ),
            _Header(state: state),
            Expanded(
              child: state.showsCategories
                  ? _CategoryGrid(menuState: state)
                  : _ProductGrid(
                      products: state.visibleProducts,
                      categories: state.menu.categories,
                      onTap: onProductTap,
                      onLongPress: onProductLongPress,
                    ),
            ),
          ],
        ),
      },
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField();

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    return BlocListener<MenuCubit, MenuState>(
      // لو القسم اتغيّر من برّه (رجوع للأقسام)، نفضّي البحث
      listenWhen: (a, b) =>
          b is MenuLoaded && b.query.isEmpty && _controller.text.isNotEmpty,
      listener: (_, _) => _controller.clear(),
      child: ValueListenableBuilder(
        valueListenable: _controller,
        builder: (context, value, _) => TextField(
          controller: _controller,
          onChanged: context.read<MenuCubit>().search,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: context.l10n.posSearchHint,
            prefixIcon: Icon(Icons.search, color: c.muted),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: context.l10n.posClear,
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _controller.clear();
                      context.read<MenuCubit>().search('');
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final MenuLoaded state;

  const _Header({required this.state});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final lang = Localizations.localeOf(context).languageCode;
    final t = AppTheme.display(
      Theme.of(context).textTheme.titleMedium,
    ).copyWith(color: c.text, fontWeight: FontWeight.w600);

    final String title;
    if (state.isSearching) {
      title = l.posSearchResults(state.visibleProducts.length);
    } else if (state.category != null) {
      title = state.category!.name(lang);
    } else {
      title = l.posCategories;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            if (state.category != null && !state.isSearching) ...[
              IconButton(
                tooltip: l.posCategories,
                onPressed: () => context.read<MenuCubit>().selectCategory(null),
                icon: const BackButtonIcon(),
              ),
              const SizedBox(width: AppTheme.spacingXs),
            ],
            Expanded(
              child: Text(title, style: t, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}

/// كل قسم بلون من لونين البراند بالتبادل — عشان الشبكة متبقاش رتيبة.
Color _tint(BuildContext context, int index) =>
    index.isEven ? context.brand.primary : context.brand.accent;

class _CategoryGrid extends StatelessWidget {
  final MenuLoaded menuState;

  const _CategoryGrid({required this.menuState});

  @override
  Widget build(BuildContext context) {
    final categories = menuState.menu.categories;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spacingMd,
        0,
        AppTheme.spacingMd,
        AppTheme.spacingMd,
      ),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisExtent: 196,
        crossAxisSpacing: AppTheme.spacingSm + 4,
        mainAxisSpacing: AppTheme.spacingSm + 4,
      ),
      itemCount: categories.length,
      itemBuilder: (context, i) => _CategoryCard(
        category: categories[i],
        count: menuState.menu.productsIn(categories[i].id).length,
        tint: _tint(context, i),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;
  final int count;
  final Color tint;

  const _CategoryCard({
    required this.category,
    required this.count,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final other = lang == 'ar' ? 'en' : 'ar';
    return PosCard(
      padding: const EdgeInsets.all(AppTheme.spacingSm + 4),
      onTap: () => context.read<MenuCubit>().selectCategory(category.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              child: Icon(categoryIcon(category.icon), color: tint, size: 44),
            ),
          ),
          const SizedBox(height: AppTheme.spacingSm + 2),
          Text(
            category.name(lang),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.display(
              t.titleSmall,
            ).copyWith(color: c.text, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  category.name(other),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall?.copyWith(color: c.muted),
                ),
              ),
              Text(
                '$count',
                style: t.labelMedium?.copyWith(
                  color: c.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  final List<Product> products;
  final List<Category> categories;
  final ValueChanged<Product> onTap;
  final ValueChanged<Product> onLongPress;

  const _ProductGrid({
    required this.products,
    required this.categories,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_outlined,
        title: context.l10n.posMenuEmpty,
      );
    }
    // كمية كل صنف في الطلب الحالي — بتظهر كشارة على الكارت
    return BlocSelector<OrderCubit, OrderState, Map<String, int>>(
      selector: (s) {
        final map = <String, int>{};
        final lines = s.current?.lines;
        if (lines != null) {
          for (final l in lines) {
            map[l.product.id] = (map[l.product.id] ?? 0) + l.quantity;
          }
        }
        return map;
      },
      builder: (context, inOrder) => GridView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.spacingMd,
          0,
          AppTheme.spacingMd,
          AppTheme.spacingMd,
        ),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 210,
          mainAxisExtent: 200,
          crossAxisSpacing: AppTheme.spacingSm + 4,
          mainAxisSpacing: AppTheme.spacingSm + 4,
        ),
        itemCount: products.length,
        itemBuilder: (context, i) {
          final p = products[i];
          final catIndex = categories.indexWhere((c) => c.id == p.categoryId);
          return _ProductCard(
            product: p,
            icon: categoryIcon(catIndex == -1 ? '' : categories[catIndex].icon),
            tint: _tint(context, catIndex.clamp(0, 99)),
            quantity: inOrder[p.id] ?? 0,
            onTap: () => onTap(p),
            onLongPress: () => onLongPress(p),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final IconData icon;
  final Color tint;
  final int quantity;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _ProductCard({
    required this.product,
    required this.icon,
    required this.tint,
    required this.quantity,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    return PosCard(
      padding: const EdgeInsets.all(AppTheme.spacingSm + 2),
      selected: quantity > 0,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                    ),
                    child: Icon(icon, color: tint, size: 36),
                  ),
                ),
                if (product.hasModifiers)
                  PositionedDirectional(
                    top: 6,
                    start: 6,
                    child: Icon(Icons.tune, size: 16, color: c.muted),
                  ),
                if (quantity > 0)
                  PositionedDirectional(
                    top: 6,
                    end: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '×$quantity',
                        style: t.labelMedium?.copyWith(
                          color: c.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          Text(
            product.name(lang),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: t.titleSmall?.copyWith(
              color: c.text,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  product.code,
                  style: t.labelSmall?.copyWith(color: c.muted),
                ),
              ),
              Text(
                context.money(product.price),
                style: t.labelLarge?.copyWith(
                  color: c.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuErrorView extends StatelessWidget {
  final String message;

  const _MenuErrorView({required this.message});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.cloud_off_outlined, size: 48, color: context.brand.muted),
        const SizedBox(height: AppTheme.spacingSm),
        Text(context.l10n.posMenuError),
        Text(message, style: TextStyle(color: context.brand.muted)),
        const SizedBox(height: AppTheme.spacingMd),
        OutlinedButton.icon(
          onPressed: () => context.read<MenuCubit>().load(),
          icon: const Icon(Icons.refresh),
          label: Text(context.l10n.commonRetry),
        ),
      ],
    ),
  );
}
