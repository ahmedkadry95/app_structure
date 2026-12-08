import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/failure_l10n.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../cubit/menu_cubit.dart';
import '../cubit/menu_state.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import '../widgets/category_bar.dart';
import '../widgets/money.dart';
import '../widgets/order_panel.dart';
import '../widgets/pos_top_bar.dart';
import '../widgets/product_grid.dart';

/// شاشة الكاشير الرئيسية.
class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<MenuCubit>()..load()),
        BlocProvider(create: (_) => sl<OrderCubit>()),
      ],
      child: const _PosView(),
    );
  }
}

class _PosView extends StatelessWidget {
  /// أقل عرض يخلّي المنيو والفاتورة جنب بعض.
  /// iPad mini بالعرض = 1133، وكل الـ iPads بالطول أقل من 1032.
  static const _sideBySideMinWidth = 1000.0;

  const _PosView();

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    return BlocListener<OrderCubit, OrderState>(
      listenWhen: (a, b) => b.event != null && a.event != b.event,
      listener: _onOrderEvent,
      child: Scaffold(
        backgroundColor: c.background,
        body: Column(
          children: [
            const PosTopBar(),
            Expanded(
              child: SafeArea(
                top: false,
                child: LayoutBuilder(
                  builder: (context, box) {
                    if (box.maxWidth >= _sideBySideMinWidth) {
                      final panelWidth = (box.maxWidth * 0.34).clamp(
                        380.0,
                        460.0,
                      );
                      return Row(
                        children: [
                          const Expanded(child: _MenuArea()),
                          VerticalDivider(width: 1, color: c.border),
                          SizedBox(
                            width: panelWidth,
                            child: const OrderPanel(wide: true),
                          ),
                        ],
                      );
                    }
                    // طولي: المنيو فوق والفاتورة تحت
                    final panelHeight = (box.maxHeight * 0.4).clamp(
                      340.0,
                      440.0,
                    );
                    return Column(
                      children: [
                        const Expanded(child: _MenuArea()),
                        Divider(height: 1, color: c.border),
                        SizedBox(
                          height: panelHeight,
                          child: const OrderPanel(wide: false),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onOrderEvent(BuildContext context, OrderState state) {
    final l = context.l10n;
    final message = switch (state.event) {
      OrderPaid(:final placed) when placed.change > 0 => l.posPaidWithChange(
        placed.number,
        context.money(placed.change),
      ),
      OrderPaid(:final placed) => l.posPaidMessage(placed.number),
      OrderHeld() => l.posOrderHeld,
      OrderPaymentFailed(:final failure) => failure.localize(context),
      null => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _MenuArea extends StatelessWidget {
  const _MenuArea();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MenuCubit, MenuState>(
      builder: (context, state) => switch (state) {
        MenuLoading() => const Center(child: CircularProgressIndicator()),
        MenuError(:final failure) => _MenuErrorView(
          message: failure.localize(context),
        ),
        MenuLoaded() => Column(
          children: [
            const SizedBox(height: AppTheme.spacingSm),
            CategoryBar(
              categories: state.menu.categories,
              selectedId: state.selectedCategoryId,
              onSelected: context.read<MenuCubit>().selectCategory,
            ),
            const SizedBox(height: AppTheme.spacingSm),
            Expanded(
              child: ProductGrid(
                products: state.visibleProducts,
                icon: categoryIcon(
                  state.menu.categories
                          .where((c) => c.id == state.selectedCategoryId)
                          .firstOrNull
                          ?.icon ??
                      '',
                ),
              ),
            ),
          ],
        ),
      },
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
