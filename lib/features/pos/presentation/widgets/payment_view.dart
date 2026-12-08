import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/tender.dart';
import '../cubit/menu_cubit.dart';
import '../cubit/menu_state.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import 'money.dart';
import 'pos_common.dart';
import 'pos_icons.dart';

/// شاشة الدفع: تقسيم الحساب على أكتر من طريقة دفع.
class PaymentView extends StatelessWidget {
  final VoidCallback onBack;

  const PaymentView({super.key, required this.onBack});

  static const _sideBySideMinWidth = 1000.0;

  @override
  Widget build(BuildContext context) {
    final menu = context.select<MenuCubit, MenuState>((m) => m.state);
    final tenders = menu is MenuLoaded ? menu.menu.tenders : const <Tender>[];
    final networks = menu is MenuLoaded
        ? menu.menu.cardNetworks
        : const <String>[];
    return BlocBuilder<OrderCubit, OrderState>(
      builder: (context, state) {
        final order = state.current;
        if (order == null) return const SizedBox.shrink();
        final main = _PaymentMain(
          order: order,
          tenders: tenders,
          cardNetworks: networks,
          isPaying: state.isPaying,
          onBack: onBack,
        );
        return LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth < _sideBySideMinWidth) return main;
            return Row(
              children: [
                Expanded(child: main),
                VerticalDivider(width: 1, color: context.brand.border),
                SizedBox(
                  width: 380,
                  child: _OrderSummary(order: order, tenders: tenders),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _PaymentMain extends StatefulWidget {
  final Order order;
  final List<Tender> tenders;
  final List<String> cardNetworks;
  final bool isPaying;
  final VoidCallback onBack;

  const _PaymentMain({
    required this.order,
    required this.tenders,
    required this.cardNetworks,
    required this.isPaying,
    required this.onBack,
  });

  @override
  State<_PaymentMain> createState() => _PaymentMainState();
}

class _PaymentMainState extends State<_PaymentMain> {
  String? _tenderId;

  /// المبلغ بالجنيه زي ما الكاشير بيكتبه ("150" أو "150.5").
  String _input = '';

  /// true = الرقم اتملا تلقائي، وأول زرار في الكيباد بيبدّله.
  bool _fresh = true;

  /// شبكة الكارت المختارة (لطرق الدفع اللي محتاجاها).
  String? _network;
  final _reference = TextEditingController();

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  String? get _selectedNetwork => _network ?? widget.cardNetworks.firstOrNull;

  /// تفاصيل الكارت/المرجع مكتملة لو طريقة الدفع محتاجاها؟
  bool get _detailsOk {
    final t = _tender;
    if (t == null) return false;
    if (t.needsCardNetwork && _selectedNetwork == null) return false;
    if (t.needsReference && _reference.text.trim().isEmpty) return false;
    return true;
  }

  Order get _order => widget.order;

  Tender? get _tender =>
      widget.tenders.where((t) => t.id == _tenderId).firstOrNull ??
      widget.tenders.firstOrNull;

  int get _amount {
    final v = double.tryParse(_input);
    return v == null ? 0 : (v * 100).round();
  }

  @override
  void initState() {
    super.initState();
    _fillRemaining();
  }

  @override
  void didUpdateWidget(covariant _PaymentMain old) {
    super.didUpdateWidget(old);
    if (old.order.remaining != _order.remaining) _fillRemaining();
  }

  void _fillRemaining() {
    final r = _order.remaining;
    _input = r > 0 ? _pounds(r) : '';
    _fresh = true;
  }

  static String _pounds(int piasters) {
    final whole = piasters ~/ 100;
    final frac = piasters % 100;
    return frac == 0 ? '$whole' : '$whole.${frac.toString().padLeft(2, '0')}';
  }

  void _key(String k) => setState(() {
    if (_fresh) {
      _input = '';
      _fresh = false;
    }
    if (k == '⌫') {
      if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
      return;
    }
    if (k == '.') {
      if (_input.contains('.')) return;
      _input = _input.isEmpty ? '0.' : '$_input.';
      return;
    }
    final dot = _input.indexOf('.');
    if (dot != -1 && _input.length - dot > 2) return; // قرشين بس
    if (_input.replaceAll('.', '').length >= 7) return;
    _input = _input == '0' ? k : '$_input$k';
  });

  void _quick(int piasters) => setState(() {
    _input = _pounds(piasters);
    _fresh = true;
  });

  /// رسالة لو المبلغ مينفعش يتضاف بالطريقة دي.
  String? _error(BuildContext context) {
    final t = _tender;
    if (t == null || _amount <= 0) return null;
    if (!t.isCash && _amount > _order.remaining) {
      return context.l10n.posOverpayNonCash;
    }
    return null;
  }

  bool get _canAdd =>
      _tender != null &&
      _detailsOk &&
      _amount > 0 &&
      _order.remaining > 0 &&
      (_tender!.isCash || _amount <= _order.remaining);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final tender = _tender;
    final error = _error(context);
    final done = _order.remaining <= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            children: [
              Row(
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: c.text,
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: widget.isPaying ? null : widget.onBack,
                    icon: const BackButtonIcon(),
                    label: Text(l.posBackToOrder),
                  ),
                  const SizedBox(width: AppTheme.spacingSm),
                  Expanded(
                    child: Text(
                      '${l.posPaymentTitle} · ${l.posOrderNumber('${_order.number}')}',
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.display(
                        t.titleLarge,
                      ).copyWith(color: c.text, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingMd),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: l.posTotal,
                      value: context.money(_order.due),
                      color: c.text,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingSm + 4),
                  Expanded(
                    child: _StatCard(
                      label: l.posPaid,
                      value: context.money(_order.paid),
                      color: c.success,
                    ),
                  ),
                  const SizedBox(width: AppTheme.spacingSm + 4),
                  Expanded(
                    child: _order.remaining < 0
                        ? _StatCard(
                            label: l.posChange,
                            value: context.money(-_order.remaining),
                            color: c.accentText,
                            highlighted: true,
                          )
                        : _StatCard(
                            label: l.posRemaining,
                            value: context.money(_order.remaining),
                            color: c.primaryText,
                            highlighted: !done,
                          ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingLg),
              SectionLabel(l.posPaymentMethod),
              Wrap(
                spacing: AppTheme.spacingSm + 4,
                runSpacing: AppTheme.spacingSm + 4,
                children: [
                  for (final tn in widget.tenders)
                    SizedBox(
                      width: 148,
                      height: 92,
                      child: PosCard(
                        padding: const EdgeInsets.all(AppTheme.spacingSm),
                        selected: tn.id == tender?.id,
                        onTap: done
                            ? null
                            : () => setState(() => _tenderId = tn.id),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              tenderIcon(tn.icon),
                              color: tn.id == tender?.id
                                  ? c.primaryText
                                  : c.muted,
                              size: 28,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              tn.name(lang),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.labelLarge?.copyWith(
                                color: c.text,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              if (!done && (tender?.needsCardNetwork ?? false)) ...[
                const SizedBox(height: AppTheme.spacingMd),
                SectionLabel(l.posCardNetwork),
                Wrap(
                  spacing: AppTheme.spacingSm,
                  runSpacing: AppTheme.spacingSm,
                  children: [
                    for (final n in widget.cardNetworks)
                      ChoiceChip(
                        label: Text(n),
                        selected: n == _selectedNetwork,
                        onSelected: (_) => setState(() => _network = n),
                      ),
                  ],
                ),
              ],
              if (!done && (tender?.needsReference ?? false)) ...[
                const SizedBox(height: AppTheme.spacingMd),
                TextField(
                  controller: _reference,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l.posReference,
                    prefixIcon: const Icon(Icons.tag),
                  ),
                ),
              ],
              const SizedBox(height: AppTheme.spacingLg),
              if (!done) ...[
                SectionLabel(l.posAmount),
                LayoutBuilder(
                  builder: (context, box) {
                    final amountCol = _AmountColumn(
                      display: _input.isEmpty ? '0' : _input,
                      error: error,
                      quick: [
                        (l.posFullAmount, _order.remaining),
                        for (final p in const [5000, 10000, 20000, 50000])
                          if (tender?.isCash ?? false) (formatAmount(p), p),
                      ],
                      onQuick: _quick,
                    );
                    final keypad = _Keypad(onKey: _key);
                    if (box.maxWidth < 620) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          amountCol,
                          const SizedBox(height: AppTheme.spacingMd),
                          keypad,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: amountCol),
                        const SizedBox(width: AppTheme.spacingLg),
                        SizedBox(width: 300, child: keypad),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppTheme.spacingMd),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, AppTheme.touchTarget),
                    backgroundColor: c.primary.withValues(alpha: 0.18),
                    foregroundColor: c.primaryText,
                  ),
                  onPressed: _canAdd
                      ? () {
                          context.read<OrderCubit>().addPayment(
                            tender!.id,
                            _amount,
                            cardNetwork: tender.needsCardNetwork
                                ? _selectedNetwork
                                : null,
                            reference: tender.needsReference
                                ? _reference.text.trim()
                                : null,
                          );
                          _reference.clear();
                        }
                      : null,
                  icon: const Icon(Icons.add),
                  label: Text(
                    l.posAddPayment(
                      context.money(_amount),
                      tender?.name(lang) ?? '',
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingLg),
              ],
              SectionLabel(l.posPayments),
              if (_order.payments.isEmpty)
                Text(
                  l.posNoPayments,
                  style: t.bodyMedium?.copyWith(color: c.muted),
                )
              else
                for (var i = 0; i < _order.payments.length; i++)
                  _PaymentRow(
                    payment: _order.payments[i],
                    tender: widget.tenders
                        .where((tn) => tn.id == _order.payments[i].tenderId)
                        .firstOrNull,
                    onRemove: widget.isPaying
                        ? null
                        : () => context.read<OrderCubit>().removePayment(i),
                  ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(top: BorderSide(color: c.border)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 60),
                backgroundColor: done ? c.success : null,
              ),
              onPressed: done && !widget.isPaying
                  ? () => context.read<OrderCubit>().complete()
                  : null,
              child: widget.isPaying
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : Text(
                      done
                          ? (_order.remaining < 0
                                ? '${l.posCompleteOrder} · ${l.posChangeDue(context.money(-_order.remaining))}'
                                : l.posCompleteOrder)
                          : l.posRemainingAmount(
                              context.money(_order.remaining),
                            ),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool highlighted;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    return PosCard(
      color: highlighted ? color.withValues(alpha: 0.10) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.bodyMedium?.copyWith(color: c.muted)),
          const SizedBox(height: AppTheme.spacingXs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: AppTheme.display(
                t.headlineSmall,
              ).copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountColumn extends StatelessWidget {
  final String display;
  final String? error;
  final List<(String, int)> quick;
  final ValueChanged<int> onQuick;

  const _AmountColumn({
    required this.display,
    required this.error,
    required this.quick,
    required this.onQuick,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(AppTheme.radius),
            border: Border.all(
              color: error == null ? c.primary : c.error,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '\u2066$display\u2069',
                  style: AppTheme.display(
                    t.headlineMedium,
                  ).copyWith(color: c.text, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                context.l10n.posCurrency,
                style: t.titleMedium?.copyWith(color: c.muted),
              ),
            ],
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: AppTheme.spacingXs),
            child: Text(error!, style: t.bodySmall?.copyWith(color: c.error)),
          ),
        const SizedBox(height: AppTheme.spacingSm + 4),
        Wrap(
          spacing: AppTheme.spacingSm,
          runSpacing: AppTheme.spacingSm,
          children: [
            for (final (label, amount) in quick)
              ActionChip(
                onPressed: () => onQuick(amount),
                labelPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                backgroundColor: c.surface,
                side: BorderSide(color: c.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                ),
                label: Text(
                  label,
                  style: TextStyle(color: c.text, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Keypad extends StatelessWidget {
  final ValueChanged<String> onKey;

  const _Keypad({required this.onKey});

  static const _keys = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['.', '0', '⌫'],
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    // الكيباد بترتيب الأرقام العادي حتى في العربي
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          for (final row in _keys)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTheme.spacingSm),
              child: Row(
                children: [
                  for (var i = 0; i < row.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppTheme.spacingSm),
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: c.text,
                            backgroundColor: c.surface,
                            side: BorderSide(color: c.border),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () => onKey(row[i]),
                          child: row[i] == '⌫'
                              ? const Icon(Icons.backspace_outlined)
                              : Text(
                                  row[i],
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final Payment payment;
  final Tender? tender;
  final VoidCallback? onRemove;

  const _PaymentRow({
    required this.payment,
    required this.tender,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingSm),
      child: PosCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingMd,
          vertical: AppTheme.spacingXs,
        ),
        child: Row(
          children: [
            TintedIcon(
              icon: tenderIcon(tender?.icon ?? ''),
              color: c.success,
              size: 40,
            ),
            const SizedBox(width: AppTheme.spacingSm + 4),
            Expanded(
              child: Text(
                tender?.name(lang) ?? payment.tenderId,
                style: t.titleSmall?.copyWith(color: c.text),
              ),
            ),
            Text(
              context.money(payment.amount),
              style: t.titleSmall?.copyWith(
                color: c.text,
                fontWeight: FontWeight.w700,
              ),
            ),
            IconButton(
              tooltip: context.l10n.posDiscard,
              color: c.muted,
              onPressed: onRemove,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}

/// ملخص الطلب على جنب شاشة الدفع.
class _OrderSummary extends StatelessWidget {
  final Order order;
  final List<Tender> tenders;

  const _OrderSummary({required this.order, required this.tenders});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    return ColoredBox(
      color: c.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.posOrderSummary,
                  style: AppTheme.display(
                    t.titleMedium,
                  ).copyWith(color: c.text, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppTheme.spacingSm),
                Wrap(
                  spacing: AppTheme.spacingSm,
                  runSpacing: AppTheme.spacingXs,
                  children: [
                    _Pill(
                      icon: orderTypeIcon(order.type),
                      text: order.type.label(context),
                    ),
                    if (order.table != null)
                      _Pill(
                        icon: Icons.table_restaurant_outlined,
                        text: l.posTableNumber(order.table!.number),
                      ),
                    if (order.customer != null)
                      _Pill(
                        icon: Icons.person_outline,
                        text: order.customer!.name,
                      ),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: c.border),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingLg,
                vertical: AppTheme.spacingSm,
              ),
              children: [
                for (final line in order.lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${line.quantity}×',
                          style: t.bodyMedium?.copyWith(
                            color: c.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingSm),
                        Expanded(
                          child: Text(
                            line.product.name(lang),
                            style: t.bodyMedium?.copyWith(color: c.text),
                          ),
                        ),
                        Text(
                          context.money(line.total),
                          style: t.bodyMedium?.copyWith(color: c.text),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Divider(height: 1, color: c.border),
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            child: Column(children: [...summaryTotals(context, order)]),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Pill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: c.muted),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: c.text, fontSize: 13)),
        ],
      ),
    );
  }
}

/// صفوف الإجمالي: أرقام السيرفر لو الطلب اتبعت، وإلا الحساب المحلي.
List<Widget> summaryTotals(BuildContext context, Order order) {
  final l = context.l10n;
  final c = context.brand;
  final server = order.synced ? order.checkout : null;
  return [
    TotalRow(
      label: l.posSubtotal,
      value: context.money(server?.subtotal ?? order.subtotal),
    ),
    if ((server?.service ?? order.service) > 0)
      TotalRow(
        label: server == null
            ? l.posService(PricingPolicy.servicePercent)
            : l.posServiceLabel,
        value: context.money(server?.service ?? order.service),
      ),
    if ((server?.deliveryFee ?? 0) > 0)
      TotalRow(
        label: l.posDeliveryFee,
        value: context.money(server!.deliveryFee),
      ),
    TotalRow(
      label: server == null
          ? l.posVat(PricingPolicy.vatPercent)
          : l.posVatLabel,
      value: context.money(server?.vat ?? order.vat),
    ),
    Divider(height: AppTheme.spacingMd, color: c.border),
    TotalRow(
      label: l.posTotal,
      value: context.money(order.due),
      emphasized: true,
    ),
  ];
}
