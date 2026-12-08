import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import 'money.dart';

Future<void> showHeldOrdersSheet(BuildContext context) {
  final cubit = context.read<OrderCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const _HeldOrdersSheet()),
  );
}

class _HeldOrdersSheet extends StatelessWidget {
  const _HeldOrdersSheet();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final theme = Theme.of(context);
    final ml = MaterialLocalizations.of(context);

    return BlocBuilder<OrderCubit, OrderState>(
      builder: (context, state) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.spacingLg,
            0,
            AppTheme.spacingLg,
            AppTheme.spacingLg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.posHeldOrders,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppTheme.spacingMd),
              if (state.held.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    l.posHeldEmpty,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.muted),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: state.held.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppTheme.spacingSm),
                    itemBuilder: (context, i) {
                      final o = state.held[i];
                      final time = ml.formatTimeOfDay(
                        TimeOfDay.fromDateTime(o.createdAt),
                      );
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${l.posItemCount(o.itemCount)} · $time',
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    Text(
                                      context.money(o.total),
                                      style: AppTheme.display(
                                        theme.textTheme.bodyMedium,
                                      ).copyWith(color: c.primaryText),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  foregroundColor: c.error,
                                  minimumSize: const Size(0, 48),
                                ),
                                onPressed: () => context
                                    .read<OrderCubit>()
                                    .discardHeld(o.id),
                                child: Text(l.posDiscard),
                              ),
                              const SizedBox(width: AppTheme.spacingSm),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(0, 48),
                                ),
                                onPressed: () {
                                  context.read<OrderCubit>().resume(o.id);
                                  Navigator.of(context).pop();
                                },
                                child: Text(l.posResume),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
