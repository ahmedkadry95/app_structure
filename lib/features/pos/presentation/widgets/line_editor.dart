import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/modifier.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/product.dart';
import 'money.dart';
import 'pos_common.dart';

/// صنف بيتعدّل: لو [line] = null يبقى صنف جديد لسه متضافش.
class LineDraft {
  final Product product;
  final OrderLine? line;

  const LineDraft({required this.product, this.line});
}

/// تفاصيل الصنف: الكمية، الإضافات، ملاحظات التحضير.
/// بتظهر مكان المنيو لحد ما الكاشير يحفظ أو يلغي.
class LineEditor extends StatefulWidget {
  final LineDraft draft;
  final IconData icon;
  final void Function(
    int quantity,
    Map<String, ModifierOption> options,
    String notes,
  )
  onSave;
  final VoidCallback onCancel;

  /// null للصنف الجديد (مفيش حاجة تتحذف).
  final VoidCallback? onDelete;

  const LineEditor({
    super.key,
    required this.draft,
    required this.icon,
    required this.onSave,
    required this.onCancel,
    this.onDelete,
  });

  @override
  State<LineEditor> createState() => _LineEditorState();
}

class _LineEditorState extends State<LineEditor> {
  late int _quantity;
  late Map<String, ModifierOption> _options;
  late final TextEditingController _notes;

  Product get _product => widget.draft.product;

  @override
  void initState() {
    super.initState();
    final line = widget.draft.line;
    _quantity = line?.quantity ?? 1;
    _options = {...(line?.options ?? _product.defaultOptions)};
    _notes = TextEditingController(text: line?.notes ?? '');
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  int get _unitPrice =>
      _product.price + _options.values.fold(0, (s, o) => s + o.price);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            children: [
              // الراس: الكود والاسم والسعر الأساسي وزرار القفل
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TintedIcon(icon: widget.icon, color: c.primary, size: 64),
                  const SizedBox(width: AppTheme.spacingMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_product.code.isNotEmpty)
                          Text(
                            _product.code,
                            style: t.labelMedium?.copyWith(color: c.muted),
                          ),
                        Text(
                          _product.name(lang),
                          style: AppTheme.display(t.headlineSmall).copyWith(
                            color: c.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l.posBasePrice} · ${context.money(_product.price)}',
                          style: t.bodyMedium?.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.posClose,
                    onPressed: widget.onCancel,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingLg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.posQuantity,
                      style: t.titleMedium?.copyWith(color: c.text),
                    ),
                  ),
                  QuantityStepper(
                    value: _quantity,
                    onChanged: (v) => setState(() => _quantity = v),
                  ),
                ],
              ),
              for (final group in _product.modifierGroups) ...[
                const SizedBox(height: AppTheme.spacingLg),
                SectionLabel(group.name(lang)),
                Wrap(
                  spacing: AppTheme.spacingSm,
                  runSpacing: AppTheme.spacingSm,
                  children: [
                    for (final option in group.options)
                      _OptionChip(
                        option: option,
                        selected: _options[group.id] == option,
                        onTap: () =>
                            setState(() => _options[group.id] = option),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppTheme.spacingLg),
              SectionLabel(l.posNotes),
              TextField(
                controller: _notes,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(hintText: l.posNotesHint),
              ),
            ],
          ),
        ),
        // الأزرار ثابتة تحت
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(top: BorderSide(color: c.border)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            child: Row(
              children: [
                if (widget.onDelete != null) ...[
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: c.error,
                      minimumSize: const Size(0, AppTheme.touchTarget),
                    ),
                    onPressed: widget.onDelete,
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l.posDeleteItem),
                  ),
                  const SizedBox(width: AppTheme.spacingSm),
                ],
                const Spacer(),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(120, AppTheme.touchTarget),
                  ),
                  onPressed: widget.onCancel,
                  child: Text(l.posCancel),
                ),
                const SizedBox(width: AppTheme.spacingSm),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(200, AppTheme.touchTarget),
                  ),
                  onPressed: () =>
                      widget.onSave(_quantity, _options, _notes.text.trim()),
                  child: Text(
                    l.posSaveWithPrice(context.money(_unitPrice * _quantity)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OptionChip extends StatelessWidget {
  final ModifierOption option;
  final bool selected;
  final VoidCallback onTap;

  const _OptionChip({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final lang = Localizations.localeOf(context).languageCode;
    final extra = option.price == 0 ? '' : '  +${formatAmount(option.price)}';
    return ChoiceChip(
      showCheckmark: false,
      selected: selected,
      onSelected: (_) => onTap(),
      labelPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      selectedColor: c.primary.withValues(alpha: 0.18),
      backgroundColor: c.surface,
      side: BorderSide(color: selected ? c.primary : c.border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      label: Text(
        '${option.name(lang)}$extra',
        style: TextStyle(
          color: selected ? c.primaryText : c.text,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}
