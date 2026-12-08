import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/failure_l10n.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/dining_table.dart';
import '../cubit/floor_cubit.dart';
import 'pos_common.dart';

/// يفتح اختيار الترابيزة كـ dialog ويرجّع اللي اتختارت.
Future<DiningTable?> showTablePicker(
  BuildContext context, {
  String? selectedId,
}) => showDialog<DiningTable>(
  context: context,
  builder: (ctx) {
    final size = MediaQuery.sizeOf(ctx);
    return Dialog(
      insetPadding: const EdgeInsets.all(AppTheme.spacingLg),
      child: SizedBox(
        width: size.width.clamp(0, 820),
        height: (size.height * 0.75).clamp(360, 720),
        child: FloorView(
          selectedId: selectedId,
          onPick: (t) => Navigator.pop(ctx, t),
          onClose: () => Navigator.pop(ctx),
        ),
      ),
    );
  },
);

/// ترابيزات الفرع مقسمة بالمناطق. الفاضية بس اللي تتختار.
class FloorView extends StatelessWidget {
  final ValueChanged<DiningTable> onPick;
  final String? selectedId;
  final VoidCallback? onClose;

  const FloorView({
    super.key,
    required this.onPick,
    this.selectedId,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<FloorCubit>()..load(),
    child: _FloorBody(onPick: onPick, selectedId: selectedId, onClose: onClose),
  );
}

class _FloorBody extends StatelessWidget {
  final ValueChanged<DiningTable> onPick;
  final String? selectedId;
  final VoidCallback? onClose;

  const _FloorBody({required this.onPick, this.selectedId, this.onClose});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    return BlocBuilder<FloorCubit, FloorState>(
      builder: (context, state) {
        final header = Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.spacingLg,
            AppTheme.spacingMd,
            AppTheme.spacingSm,
            AppTheme.spacingSm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.posChooseTable,
                  style: AppTheme.display(
                    t.titleLarge,
                  ).copyWith(color: c.text, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: l.posRefresh,
                onPressed: state.loading
                    ? null
                    : () => context.read<FloorCubit>().load(),
                icon: const Icon(Icons.refresh),
              ),
              if (onClose != null)
                IconButton(
                  tooltip: l.posCancel,
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
        );

        final Widget body;
        if (state.loading && state.areas.isEmpty) {
          body = const Center(child: CircularProgressIndicator());
        } else if (state.failure != null && state.areas.isEmpty) {
          body = EmptyState(
            icon: Icons.cloud_off_outlined,
            title: state.failure!.localize(context),
          );
        } else if (state.areas.every((a) => a.tables.isEmpty)) {
          body = EmptyState(
            icon: Icons.table_restaurant_outlined,
            title: l.posNoTables,
          );
        } else {
          body = ListView(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingLg,
              0,
              AppTheme.spacingLg,
              AppTheme.spacingLg,
            ),
            children: [
              for (final area in state.areas)
                if (area.tables.isNotEmpty) ...[
                  SectionLabel(area.name(lang)),
                  Wrap(
                    spacing: AppTheme.spacingSm + 4,
                    runSpacing: AppTheme.spacingSm + 4,
                    children: [
                      for (final table in area.tables)
                        _TableTile(
                          key: ValueKey('table-${table.id}'),
                          table: table,
                          selected: table.id == selectedId,
                          onTap: table.isFree || table.id == selectedId
                              ? () => onPick(table)
                              : null,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingMd),
                ],
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Expanded(child: body),
          ],
        );
      },
    );
  }
}

class _TableTile extends StatelessWidget {
  final DiningTable table;
  final bool selected;
  final VoidCallback? onTap;

  const _TableTile({
    super.key,
    required this.table,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final (status, color) = switch (table.status) {
      TableStatus.available => (l.posTableFree, c.success),
      TableStatus.occupied => (l.posTableBusy, c.accentText),
      TableStatus.reserved => (l.posTableReserved, c.primaryText),
      TableStatus.blocked => (l.posTableBlocked, c.muted),
    };
    return SizedBox(
      width: 128,
      height: 108,
      child: Opacity(
        opacity: onTap == null ? 0.55 : 1,
        child: PosCard(
          padding: const EdgeInsets.all(AppTheme.spacingSm),
          selected: selected,
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                table.number,
                style: AppTheme.display(
                  t.headlineSmall,
                ).copyWith(color: c.text, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chair_outlined, size: 14, color: c.muted),
                  const SizedBox(width: 4),
                  Text(
                    '${table.seats}',
                    style: t.labelMedium?.copyWith(color: c.muted),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
