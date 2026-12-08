import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/order.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import 'money.dart';
import 'pos_common.dart';
import 'pos_icons.dart';

/// تبويب الطلبات: المعلّقة (تكمّلها) والمدفوعة في الوردية دي.
class OrdersTab extends StatelessWidget {
  /// بيتنادى لما الكاشير يكمّل طلب معلّق — عشان نرجع لنقطة البيع.
  final VoidCallback onResumed;

  const OrdersTab({super.key, required this.onResumed});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocBuilder<OrderCubit, OrderState>(
      builder: (context, state) {
        if (state.held.isEmpty && state.completed.isEmpty) {
          return EmptyState(
            icon: Icons.receipt_long_outlined,
            title: l.posNoOrders,
            hint: l.posNoOrdersHint,
          );
        }
        final cubit = context.read<OrderCubit>();
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.all(AppTheme.spacingLg),
              children: [
                SectionLabel('${l.posHeldOrders} · ${state.held.length}'),
                if (state.held.isEmpty)
                  _Muted(l.posHeldEmpty)
                else
                  for (final o in state.held)
                    _OrderCard(
                      order: o,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: context.brand.error,
                            ),
                            onPressed: () => cubit.discardHeld(o.id),
                            child: Text(l.posDiscard),
                          ),
                          const SizedBox(width: AppTheme.spacingXs),
                          FilledButton(
                            onPressed: () {
                              cubit.resume(o.id);
                              onResumed();
                            },
                            child: Text(l.posResume),
                          ),
                        ],
                      ),
                    ),
                const SizedBox(height: AppTheme.spacingLg),
                SectionLabel(
                  '${l.posCompletedOrders} · ${state.completed.length}',
                ),
                if (state.completed.isEmpty)
                  _Muted(l.posNoCompleted)
                else
                  for (final p in state.completed)
                    _OrderCard(
                      order: p.order,
                      time: p.paidAt,
                      trailing: Icon(
                        Icons.check_circle,
                        color: context.brand.success,
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Muted extends StatelessWidget {
  final String text;
  const _Muted(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingSm),
    child: Text(text, style: TextStyle(color: context.brand.muted)),
  );
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final DateTime? time;
  final Widget trailing;

  const _OrderCard({required this.order, required this.trailing, this.time});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final when = TimeOfDay.fromDateTime(time ?? order.createdAt);
    final details = [
      order.type.label(context),
      l.posItemCount(order.itemCount),
      MaterialLocalizations.of(context).formatTimeOfDay(when),
      ?order.customer?.name,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      child: PosCard(
        child: Row(
          children: [
            TintedIcon(icon: orderTypeIcon(order.type), color: c.primary),
            const SizedBox(width: AppTheme.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.posOrderNumber('${order.number}'),
                    style: t.titleMedium?.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(details, style: t.bodySmall?.copyWith(color: c.muted)),
                ],
              ),
            ),
            Text(
              context.money(order.due),
              style: t.titleMedium?.copyWith(
                color: c.text,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: AppTheme.spacingMd),
            trailing,
          ],
        ),
      ),
    );
  }
}
