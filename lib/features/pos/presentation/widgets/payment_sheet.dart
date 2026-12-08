import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/order.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import 'money.dart';

Future<void> showPaymentSheet(BuildContext context) {
  final cubit = context.read<OrderCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const _PaymentSheet()),
  );
}

class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet();

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  PaymentMethod _method = PaymentMethod.cash;
  final _received = TextEditingController();

  @override
  void dispose() {
    _received.dispose();
    super.dispose();
  }

  /// المبلغ المكتوب بالقرش.
  int get _tendered {
    final v = double.tryParse(_received.text.replaceAll(',', '').trim());
    return v == null ? 0 : (v * 100).round();
  }

  void _setReceived(int piasters) {
    setState(() => _received.text = formatAmount(piasters).replaceAll(',', ''));
  }

  /// اقتراحات سريعة: بالظبط، وأقرب 50/100/200 جنيه فوق الإجمالي.
  List<int> _quickAmounts(int total) {
    final out = <int>{total};
    for (final step in const [5000, 10000, 20000]) {
      out.add(((total + step - 1) ~/ step) * step);
    }
    return out.toList()..sort();
  }

  Future<void> _confirm(Order order) async {
    final tendered = _method == PaymentMethod.cash ? _tendered : order.total;
    final ok = await context.read<OrderCubit>().pay(
      method: _method,
      tendered: tendered,
    );
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final theme = Theme.of(context);

    return BlocBuilder<OrderCubit, OrderState>(
      builder: (context, state) {
        final order = state.current;
        final total = order.total;
        final isCash = _method == PaymentMethod.cash;
        final change = _tendered - total;
        final canPay =
            !state.isPaying && !order.isEmpty && (!isCash || change >= 0);

        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppTheme.spacingLg,
            0,
            AppTheme.spacingLg,
            AppTheme.spacingLg + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.posPaymentTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingMd),
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingMd),
                  decoration: BoxDecoration(
                    color: c.background,
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.posTotal,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        context.money(total),
                        style: AppTheme.display(theme.textTheme.headlineMedium)
                            .copyWith(
                              color: c.primaryText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.spacingMd),
                SegmentedButton<PaymentMethod>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    minimumSize: const Size(0, 56),
                    selectedBackgroundColor: c.primary,
                    selectedForegroundColor: c.onPrimary,
                    side: BorderSide(color: c.border),
                  ),
                  segments: [
                    ButtonSegment(
                      value: PaymentMethod.cash,
                      icon: const Icon(Icons.payments_outlined),
                      label: Text(l.posCash),
                    ),
                    ButtonSegment(
                      value: PaymentMethod.card,
                      icon: const Icon(Icons.credit_card),
                      label: Text(l.posCard),
                    ),
                  ],
                  selected: {_method},
                  onSelectionChanged: (s) => setState(() => _method = s.first),
                ),
                const SizedBox(height: AppTheme.spacingMd),
                if (isCash) ...[
                  TextField(
                    controller: _received,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    textDirection: TextDirection.ltr,
                    style: AppTheme.display(theme.textTheme.titleLarge),
                    decoration: InputDecoration(
                      labelText: l.posReceived,
                      suffixIcon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(l.posCurrency),
                      ),
                      suffixIconConstraints: const BoxConstraints(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppTheme.spacingSm),
                  Wrap(
                    spacing: AppTheme.spacingSm,
                    runSpacing: AppTheme.spacingSm,
                    children: [
                      for (final amount in _quickAmounts(total))
                        ActionChip(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          label: Text(
                            amount == total
                                ? '${l.posExact} · ${formatAmount(amount)}'
                                : formatAmount(amount),
                          ),
                          onPressed: () => _setReceived(amount),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingMd),
                  Row(
                    children: [
                      Expanded(child: Text(l.posChange)),
                      Text(
                        _received.text.isEmpty
                            ? '—'
                            : change < 0
                            ? l.posAmountTooLow
                            : context.money(change),
                        style: AppTheme.display(theme.textTheme.titleLarge)
                            .copyWith(
                              color: change < 0 && _received.text.isNotEmpty
                                  ? c.error
                                  : c.accentText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ] else
                  Row(
                    children: [
                      Icon(Icons.contactless_outlined, color: c.accentText),
                      const SizedBox(width: AppTheme.spacingSm),
                      Expanded(child: Text(l.posCardHint)),
                    ],
                  ),
                const SizedBox(height: AppTheme.spacingLg),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(60),
                  ),
                  onPressed: canPay ? () => _confirm(order) : null,
                  child: state.isPaying
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l.posConfirmPayment),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
