import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/product.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import 'money.dart';

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final IconData icon;

  const ProductGrid({super.key, required this.products, required this.icon});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return Center(
        child: Text(
          context.l10n.posMenuEmpty,
          style: TextStyle(color: context.brand.muted),
        ),
      );
    }

    // الكمية اللي في الطلب لكل صنف — عشان نعلّم الكارت
    return BlocSelector<OrderCubit, OrderState, Map<String, int>>(
      selector: (s) => {
        for (final l in s.current.lines) l.product.id: l.quantity,
      },
      builder: (context, quantities) => GridView.builder(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.spacingMd,
          AppTheme.spacingXs,
          AppTheme.spacingMd,
          AppTheme.spacingMd,
        ),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisExtent: 150,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: products.length,
        itemBuilder: (context, i) => ProductTile(
          product: products[i],
          icon: icon,
          quantity: quantities[products[i].id] ?? 0,
        ),
      ),
    );
  }
}

class ProductTile extends StatelessWidget {
  final Product product;
  final IconData icon;
  final int quantity;

  const ProductTile({
    super.key,
    required this.product,
    required this.icon,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final inOrder = quantity > 0;

    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        side: BorderSide(
          color: inOrder ? c.primary : c.border,
          width: inOrder ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.read<OrderCubit>().add(product),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: c.primary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                    ),
                    child: Icon(icon, color: c.primaryText, size: 24),
                  ),
                  const Spacer(),
                  if (inOrder)
                    Container(
                      constraints: const BoxConstraints(minWidth: 32),
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '×$quantity',
                        style: AppTheme.display(theme.textTheme.labelLarge)
                            .copyWith(
                              color: c.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                product.name(lang),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.money(product.price),
                style: AppTheme.display(
                  theme.textTheme.bodyMedium,
                ).copyWith(color: c.primaryText, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
