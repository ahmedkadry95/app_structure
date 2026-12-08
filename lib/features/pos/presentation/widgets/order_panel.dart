import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/config/app_config.dart';
import '../../domain/entities/order.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import 'customer_dialogs.dart';
import 'floor_view.dart';
import 'money.dart';
import 'payment_view.dart' show summaryTotals;
import 'pos_common.dart';
import 'pos_icons.dart';

/// الفاتورة: اختيار نوع الطلب، وبعدين الأصناف والإجمالي.
class OrderPanel extends StatelessWidget {
  /// true = عمود جنب المنيو (بالعرض). false = شريط تحت المنيو (بالطول).
  final bool wide;
  final ValueChanged<OrderLine> onLineTap;
  final VoidCallback onPay;

  const OrderPanel({
    super.key,
    required this.wide,
    required this.onLineTap,
    required this.onPay,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.brand.surface,
      child: BlocBuilder<OrderCubit, OrderState>(
        buildWhen: (a, b) => a.current != b.current,
        builder: (context, state) {
          final order = state.current;
          if (order == null) return _TypeChooser(wide: wide);
          final lines = _Lines(order: order, onTap: onLineTap);
          final summary = _Summary(order: order, onPay: onPay);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(order: order, compact: !wide),
              Divider(height: 1, color: context.brand.border),
              Expanded(
                child: wide
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: lines),
                          summary,
                        ],
                      )
                    // بالطول: الأصناف على جنب والإجمالي على الجنب التاني
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: lines),
                          VerticalDivider(
                            width: 1,
                            color: context.brand.border,
                          ),
                          SizedBox(
                            width: 340,
                            // لو المساحة ضيّقة الإجمالي بيتمرّر بدل ما يقصّ
                            child: SingleChildScrollView(
                              reverse: true,
                              child: summary,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── اختيار نوع الطلب ──

class _TypeChooser extends StatelessWidget {
  final bool wide;

  const _TypeChooser({required this.wide});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final cards = [
      for (final type in OrderType.values)
        _TypeCard(
          type: type,
          onTap: () => context.read<OrderCubit>().start(type),
          horizontal: wide,
        ),
    ];
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            l.posNewOrder,
            style: AppTheme.display(
              t.headlineSmall,
            ).copyWith(color: c.text, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppTheme.spacingXs),
          Text(l.posChooseType, style: t.bodyLarge?.copyWith(color: c.muted)),
          const SizedBox(height: AppTheme.spacingLg),
          if (wide)
            for (final card in cards) ...[
              card,
              const SizedBox(height: AppTheme.spacingSm + 4),
            ]
          else
            SizedBox(
              height: 184,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppTheme.spacingSm + 4),
                    Expanded(child: cards[i]),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final OrderType type;
  final VoidCallback onTap;
  final bool horizontal;

  const _TypeCard({
    required this.type,
    required this.onTap,
    required this.horizontal,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final color = switch (type) {
      OrderType.takeaway => c.primary,
      OrderType.dineIn => c.accent,
      OrderType.delivery => c.primaryText,
    };
    final texts = [
      Text(
        type.label(context),
        style: AppTheme.display(
          t.titleMedium,
        ).copyWith(color: c.text, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 2),
      Text(type.hint(context), style: t.bodySmall?.copyWith(color: c.muted)),
    ];
    final icon = TintedIcon(icon: orderTypeIcon(type), color: color, size: 56);
    return PosCard(
      onTap: onTap,
      child: horizontal
          ? Row(
              children: [
                icon,
                const SizedBox(width: AppTheme.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: texts,
                  ),
                ),
                Icon(Icons.chevron_right, color: c.muted),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(height: AppTheme.spacingSm),
                ...texts,
              ],
            ),
    );
  }
}

// ── الراس: رقم الطلب، النوع، العميل ──

class _Header extends StatelessWidget {
  final Order order;

  /// بالطول: الرقم والنوع والعميل في سطر واحد عشان نوفّر ارتفاع.
  final bool compact;

  const _Header({required this.order, required this.compact});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final cubit = context.read<OrderCubit>();
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.posOrderNumber('${order.number}'),
          style: AppTheme.display(
            t.titleLarge,
          ).copyWith(color: c.text, fontWeight: FontWeight.w700),
        ),
        Text(
          l.posItemCount(order.itemCount),
          style: t.bodySmall?.copyWith(color: c.muted),
        ),
      ],
    );
    final actions = [
      if (compact)
        IconButton(
          tooltip: l.posNewOrder,
          color: c.primaryText,
          onPressed: cubit.newOrder,
          icon: const Icon(Icons.add_circle_outline),
        )
      else
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: c.primaryText,
            minimumSize: const Size(0, 48),
          ),
          onPressed: cubit.newOrder,
          icon: const Icon(Icons.add),
          label: Text(l.posNewOrder),
        ),
      IconButton(
        tooltip: l.posClear,
        color: c.muted,
        onPressed: order.isEmpty ? null : () => _confirmClear(context, cubit),
        icon: const Icon(Icons.delete_outline),
      ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.spacingMd,
        AppTheme.spacingSm,
        AppTheme.spacingSm,
        AppTheme.spacingSm + 4,
      ),
      child: compact
          ? Row(
              children: [
                title,
                const SizedBox(width: AppTheme.spacingMd),
                _TypeChip(type: order.type),
                if (order.type == OrderType.dineIn) ...[
                  const SizedBox(width: AppTheme.spacingSm),
                  _TableChip(order: order, compact: true),
                ],
                const SizedBox(width: AppTheme.spacingSm),
                Expanded(child: _CustomerChip(order: order)),
                const SizedBox(width: AppTheme.spacingSm),
                ...actions,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: title),
                    ...actions,
                  ],
                ),
                const SizedBox(height: AppTheme.spacingSm),
                if (order.type == OrderType.dineIn) ...[
                  // صالة: النوع والترابيزة في سطر، والعميل في سطر لوحده
                  Row(
                    children: [
                      _TypeChip(type: order.type),
                      const SizedBox(width: AppTheme.spacingSm),
                      Flexible(child: _TableChip(order: order)),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingSm),
                  _CustomerChip(order: order),
                ] else
                  Row(
                    children: [
                      _TypeChip(type: order.type),
                      const SizedBox(width: AppTheme.spacingSm),
                      Expanded(child: _CustomerChip(order: order)),
                    ],
                  ),
              ],
            ),
    );
  }

  Future<void> _confirmClear(BuildContext context, OrderCubit cubit) async {
    final l = context.l10n;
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
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.posClear),
          ),
        ],
      ),
    );
    if (ok ?? false) cubit.clear();
  }
}

class _TypeChip extends StatelessWidget {
  final OrderType type;

  const _TypeChip({required this.type});

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    return PopupMenuButton<OrderType>(
      tooltip: '',
      position: PopupMenuPosition.under,
      initialValue: type,
      onSelected: context.read<OrderCubit>().setType,
      itemBuilder: (context) => [
        for (final t in OrderType.values)
          PopupMenuItem(
            value: t,
            height: 52,
            child: Row(
              children: [
                Icon(orderTypeIcon(t), color: c.muted),
                const SizedBox(width: AppTheme.spacingSm),
                Text(t.label(context)),
              ],
            ),
          ),
      ],
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingSm + 4),
        decoration: BoxDecoration(
          color: c.primary.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(orderTypeIcon(type), size: 20, color: c.primaryText),
            const SizedBox(width: 6),
            Text(
              type.label(context),
              style: TextStyle(
                color: c.primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
            Icon(Icons.expand_more, size: 20, color: c.primaryText),
          ],
        ),
      ),
    );
  }
}

/// الترابيزة (للصالة) — الضغط بيفتح اختيار الترابيزة.
class _TableChip extends StatelessWidget {
  final Order order;

  /// أيقونة + الرقم بس (الهيدر الضيق بالطول).
  final bool compact;

  const _TableChip({required this.order, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final table = order.table;
    final fg = table == null ? c.accentText : c.primaryText;
    final label = table == null
        ? context.l10n.posPickTable
        : context.l10n.posTableNumber(table.number);
    return Tooltip(
      message: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        onTap: () async {
          final cubit = context.read<OrderCubit>();
          final picked = await showTablePicker(context, selectedId: table?.id);
          if (picked != null) cubit.setTable(picked);
        },
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingSm + 2,
          ),
          decoration: BoxDecoration(
            color: table == null
                ? c.accent.withValues(alpha: 0.16)
                : c.primary.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.table_restaurant_outlined, size: 20, color: fg),
              if (!compact || table != null) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    compact ? table!.number : label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: fg, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerChip extends StatelessWidget {
  final Order order;

  const _CustomerChip({required this.order});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final cubit = context.read<OrderCubit>();
    final customer = order.customer;

    if (customer != null) {
      return Container(
        height: 44,
        padding: const EdgeInsetsDirectional.only(start: 12),
        decoration: BoxDecoration(
          color: c.accent.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        child: Row(
          children: [
            Icon(Icons.person_outline, size: 20, color: c.accentText),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                customer.name,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.accentText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: l.posRemoveCustomer,
              iconSize: 18,
              color: c.accentText,
              onPressed: () => cubit.setCustomer(null),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 44),
              foregroundColor: c.text,
              side: BorderSide(color: c.border),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onPressed: () async {
              final picked = await showCustomerSearch(context);
              if (picked != null) cubit.setCustomer(picked);
            },
            icon: Icon(Icons.search, size: 20, color: c.muted),
            label: Text(l.posCustomerSearch, overflow: TextOverflow.ellipsis),
          ),
        ),
        const SizedBox(width: AppTheme.spacingXs),
        IconButton.outlined(
          tooltip: l.posAddCustomer,
          style: IconButton.styleFrom(
            side: BorderSide(color: c.border),
            minimumSize: const Size(44, 44),
          ),
          onPressed: () async {
            final added = await showAddCustomerDialog(context);
            if (added != null) cubit.setCustomer(added);
          },
          icon: Icon(Icons.person_add_alt, size: 20, color: c.text),
        ),
      ],
    );
  }
}

// ── الأصناف ──

class _Lines extends StatelessWidget {
  final Order order;
  final ValueChanged<OrderLine> onTap;

  const _Lines({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (order.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: l.posOrderEmpty,
        hint: l.posOrderEmptyHint,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingXs),
      itemCount: order.lines.length,
      separatorBuilder: (_, _) => Divider(
        height: 1,
        indent: AppTheme.spacingMd,
        endIndent: AppTheme.spacingMd,
        color: context.brand.border,
      ),
      itemBuilder: (context, i) =>
          _LineTile(line: order.lines[i], onTap: () => onTap(order.lines[i])),
    );
  }
}

class _LineTile extends StatelessWidget {
  final OrderLine line;
  final VoidCallback onTap;

  const _LineTile({required this.line, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final details = [
      ...line.options.values.map((o) => o.name(lang)),
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingMd,
          vertical: AppTheme.spacingSm + 4,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.background,
                border: Border.all(color: c.border),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${line.quantity}',
                style: t.titleSmall?.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spacingSm + 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.product.name(lang),
                    style: t.titleSmall?.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (details.isNotEmpty)
                    Text(details, style: t.bodySmall?.copyWith(color: c.muted)),
                  if (line.notes.isNotEmpty)
                    Row(
                      children: [
                        Icon(
                          Icons.sticky_note_2_outlined,
                          size: 14,
                          color: c.primaryText,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            line.notes,
                            style: t.bodySmall?.copyWith(color: c.primaryText),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppTheme.spacingSm),
            Text(
              context.money(line.total),
              style: t.titleSmall?.copyWith(
                color: c.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── الإجمالي والأزرار ──

class _Summary extends StatelessWidget {
  final Order order;
  final VoidCallback onPay;

  const _Summary({required this.order, required this.onPay});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final cubit = context.read<OrderCubit>();
    final busy = context.select<OrderCubit, bool>((o) => o.state.isPaying);
    // مع السيرفر الحقيقي الخدمة والضريبة بتتحسب هناك — قبل "الدفع" بنعرض
    // المجموع بس بدل نسب محلية ممكن تكون غلط.
    final estimateOnly = !AppConfig.useMock && !order.synced;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (estimateOnly) ...[
              TotalRow(
                label: l.posSubtotal,
                value: context.money(order.subtotal),
                emphasized: true,
              ),
              const SizedBox(height: 2),
              Text(
                l.posTaxAtPayment,
                style: TextStyle(color: c.muted, fontSize: 13),
              ),
            ] else
              ...summaryTotals(context, order),
            const SizedBox(height: AppTheme.spacingSm + 4),
            Row(
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, AppTheme.touchTarget),
                    foregroundColor: c.text,
                    side: BorderSide(color: c.border),
                  ),
                  onPressed: order.isEmpty || busy ? null : cubit.hold,
                  icon: const Icon(Icons.pause_circle_outline),
                  label: Text(l.posHold),
                ),
                const SizedBox(width: AppTheme.spacingSm),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, AppTheme.touchTarget),
                    ),
                    onPressed: order.isEmpty || busy ? null : onPay,
                    child: busy
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : Text(
                            estimateOnly
                                ? l.posPay
                                : l.posPayAmount(context.money(order.due)),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
