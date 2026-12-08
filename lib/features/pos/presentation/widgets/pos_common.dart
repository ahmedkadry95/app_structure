import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/order.dart';

extension OrderTypeL10n on OrderType {
  String label(BuildContext context) {
    final l = context.l10n;
    return switch (this) {
      OrderType.takeaway => l.posTypeTakeaway,
      OrderType.dineIn => l.posTypeDineIn,
      OrderType.delivery => l.posTypeDelivery,
    };
  }

  String hint(BuildContext context) {
    final l = context.l10n;
    return switch (this) {
      OrderType.takeaway => l.posTypeTakeawayHint,
      OrderType.dineIn => l.posTypeDineInHint,
      OrderType.delivery => l.posTypeDeliveryHint,
    };
  }
}

/// مكان الصورة: مربع ملوّن بهدوء وفيه أيقونة.
/// لما الأصناف يبقى ليها صور من السيرفر، تتحط هنا.
class TintedIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final double? iconSize;
  final double radius;

  const TintedIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 48,
    this.iconSize,
    this.radius = AppTheme.radius,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(radius),
    ),
    child: Icon(icon, color: color, size: iconSize ?? size * 0.5),
  );
}

/// كارت بحدود خفيفة — الأساس لكل الكروت في الشاشة.
class PosCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final EdgeInsetsGeometry padding;
  final Color? color;

  const PosCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.padding = const EdgeInsets.all(AppTheme.spacingMd),
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      side: BorderSide(
        color: selected ? c.primary : c.border,
        width: selected ? 2 : 1,
      ),
    );
    return Material(
      color:
          color ?? (selected ? c.primary.withValues(alpha: 0.08) : c.surface),
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// عنوان صغير فوق كل جزء.
class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppTheme.spacingSm),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: context.brand.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// سطر في ملخص الفاتورة: عنوان على جنب والمبلغ على الجنب التاني.
class TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasized;

  const TotalRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.brand;
    final style = emphasized
        ? AppTheme.display(
            t.titleLarge,
          ).copyWith(color: c.text, fontWeight: FontWeight.w700)
        : t.bodyLarge?.copyWith(color: c.muted);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

/// حالة فاضية في نص المكان.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? hint;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TintedIcon(icon: icon, color: c.muted, size: 64),
            const SizedBox(height: AppTheme.spacingMd),
            Text(
              title,
              textAlign: TextAlign.center,
              style: t.titleMedium?.copyWith(color: c.text),
            ),
            if (hint != null) ...[
              const SizedBox(height: AppTheme.spacingXs),
              Text(
                hint!,
                textAlign: TextAlign.center,
                style: t.bodyMedium?.copyWith(color: c.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// الكمية: − رقم +
class QuantityStepper extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final double size;

  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.size = 52,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    Widget button(IconData icon, VoidCallback? onTap) => SizedBox.square(
      dimension: size,
      child: IconButton.outlined(
        onPressed: onTap,
        style: IconButton.styleFrom(
          side: BorderSide(color: c.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
        ),
        icon: Icon(icon),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(Icons.remove, value > min ? () => onChanged(value - 1) : null),
        SizedBox(
          width: size,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppTheme.display(
              Theme.of(context).textTheme.titleLarge,
            ).copyWith(color: c.text, fontWeight: FontWeight.w700),
          ),
        ),
        button(Icons.add, () => onChanged(value + 1)),
      ],
    );
  }
}
