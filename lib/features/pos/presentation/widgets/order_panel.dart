import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/order.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import 'money.dart';
import 'payment_sheet.dart';

/// لوحة الفاتورة.
///
/// [wide] = true: عمود جنب المنيو (العرض الأفقي).
/// [wide] = false: شريط تحت المنيو (الطولي) — البنود والإجماليات جنب بعض.
class OrderPanel extends StatelessWidget {
  final bool wide;

  const OrderPanel({super.key, required this.wide});

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    return BlocBuilder<OrderCubit, OrderState>(
      buildWhen: (a, b) => a.current != b.current || a.isPaying != b.isPaying,
      builder: (context, state) {
        final order = state.current;
        final header = _Header(order: order);
        final lines = _Lines(order: order);
        final summary = _Summary(order: order, isPaying: state.isPaying);

        return DecoratedBox(
          decoration: BoxDecoration(color: c.surface),
          child: wide
              ? Column(
                  children: [
                    header,
                    const Divider(),
                    Expanded(child: lines),
                    const Divider(),
                    summary,
                  ],
                )
              : Column(
                  children: [
                    header,
                    const Divider(),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: lines),
                          const VerticalDivider(width: 1),
                          // الإجماليات وزرار الدفع تحت، قريب من إيد الكاشير
                          SizedBox(
                            width: 340,
                            child: LayoutBuilder(
                              builder: (context, box) => SingleChildScrollView(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: box.maxHeight,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [summary],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final Order order;

  const _Header({required this.order});

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppTheme.spacingMd,
        AppTheme.spacingSm,
        AppTheme.spacingSm,
        AppTheme.spacingSm,
      ),
      child: Row(
        children: [
          Icon(Icons.receipt_long_outlined, color: c.primaryText),
          const SizedBox(width: AppTheme.spacingSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.posCurrentOrder,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  context.l10n.posItemCount(order.itemCount),
                  style: theme.textTheme.bodySmall?.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: c.error,
              minimumSize: const Size(0, 48),
            ),
            onPressed: order.isEmpty ? null : () => _confirmClear(context),
            icon: const Icon(Icons.delete_sweep_outlined),
            label: Text(context.l10n.posClear),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final l = context.l10n;
    final cubit = context.read<OrderCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.posClearConfirmTitle),
        content: Text(l.posClearConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.posCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: ctx.brand.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.posClear),
          ),
        ],
      ),
    );
    if (ok == true) cubit.clear();
  }
}

class _Lines extends StatelessWidget {
  final Order order;

  const _Lines({required this.order});

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    if (order.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.touch_app_outlined, size: 40, color: c.muted),
              const SizedBox(height: AppTheme.spacingSm),
              Text(
                context.l10n.posOrderEmpty,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTheme.spacingXs),
              Text(
                context.l10n.posOrderEmptyHint,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.muted),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingXs),
      itemCount: order.lines.length,
      separatorBuilder: (_, _) => const Divider(
        indent: AppTheme.spacingMd,
        endIndent: AppTheme.spacingMd,
      ),
      itemBuilder: (context, i) => _LineTile(line: order.lines[i]),
    );
  }
}

class _LineTile extends StatelessWidget {
  final OrderLine line;

  const _LineTile({required this.line});

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final cubit = context.read<OrderCubit>();

    return Dismissible(
      key: ValueKey(line.product.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => cubit.remove(line.product.id),
      background: ColoredBox(
        color: c.error.withValues(alpha: 0.18),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingLg),
            child: Icon(Icons.delete_outline, color: c.error),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingMd,
          vertical: 6,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.product.name(lang),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    context.money(line.product.price),
                    style: theme.textTheme.bodySmall?.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            _QtyStepper(
              quantity: line.quantity,
              onMinus: () => cubit.decrement(line.product.id),
              onPlus: () => cubit.increment(line.product.id),
            ),
            SizedBox(
              width: 96,
              child: Text(
                context.money(line.total),
                textAlign: TextAlign.end,
                style: AppTheme.display(
                  theme.textTheme.bodyMedium,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _QtyStepper({
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    Widget btn(IconData icon, VoidCallback onTap) => SizedBox.square(
      dimension: 44,
      child: IconButton(
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: c.background,
          side: BorderSide(color: c.border),
        ),
        icon: Icon(icon, size: 20, color: c.text),
        onPressed: onTap,
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        btn(quantity == 1 ? Icons.delete_outline : Icons.remove, onMinus),
        SizedBox(
          width: 36,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: AppTheme.display(
              Theme.of(context).textTheme.titleMedium,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        btn(Icons.add, onPlus),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  final Order order;
  final bool isPaying;

  const _Summary({required this.order, required this.isPaying});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final theme = Theme.of(context);

    Widget row(String label, int amount) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: c.muted)),
          ),
          Text(context.money(amount)),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          row(l.posSubtotal, order.subtotal),
          row(l.posService(PricingPolicy.servicePercent), order.service),
          row(l.posVat(PricingPolicy.vatPercent), order.vat),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppTheme.spacingSm),
            child: Divider(),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.posTotal,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                context.money(order.total),
                style: AppTheme.display(
                  theme.textTheme.headlineSmall,
                ).copyWith(color: c.primaryText, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 60),
                  ),
                  onPressed: order.isEmpty
                      ? null
                      : () => context.read<OrderCubit>().hold(),
                  icon: const Icon(Icons.pause_circle_outline),
                  label: Text(l.posHold),
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Expanded(
                flex: 3,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 60)),
                  onPressed: order.isEmpty || isPaying
                      ? null
                      : () => showPaymentSheet(context),
                  icon: const Icon(Icons.payments_outlined),
                  label: Text(l.posPay),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
