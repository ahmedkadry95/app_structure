import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/failure_l10n.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/shift.dart';
import '../cubit/shift_cubit.dart';
import 'pos_common.dart';

/// مفيش وردية مفتوحة: الكاشير يختار الجهاز ويكتب العهدة ويفتحها.
class OpenShiftView extends StatelessWidget {
  /// بعد ما الوردية تتفتح (الشاشة بتعيد تحميل المنيو).
  final VoidCallback onOpened;

  const OpenShiftView({super.key, required this.onOpened});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ShiftCubit>()..load(),
    child: BlocConsumer<ShiftCubit, ShiftState>(
      listenWhen: (a, b) =>
          (b.opened != null && a.opened != b.opened) ||
          (b.failure != null && a.failure != b.failure && b.setup != null),
      listener: (context, state) {
        if (state.opened != null) {
          onOpened();
          return;
        }
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(state.failure!.localize(context))),
          );
      },
      builder: (context, state) {
        final setup = state.setup;
        if (state.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (setup == null) {
          return EmptyState(
            icon: Icons.cloud_off_outlined,
            title: state.failure?.localize(context) ?? context.l10n.errorServer,
            hint: context.l10n.posRetryHint,
          );
        }
        return _OpenShiftForm(setup: setup, opening: state.opening);
      },
    ),
  );
}

class _OpenShiftForm extends StatefulWidget {
  final ShiftSetup setup;
  final bool opening;

  const _OpenShiftForm({required this.setup, required this.opening});

  @override
  State<_OpenShiftForm> createState() => _OpenShiftFormState();
}

class _OpenShiftFormState extends State<_OpenShiftForm> {
  late String? _terminalId = widget.setup.terminals.firstOrNull?.id;
  late final _float = TextEditingController(
    text: _pounds(widget.setup.suggestedFloat),
  );

  static String _pounds(int piasters) {
    final whole = piasters ~/ 100;
    final frac = piasters % 100;
    return frac == 0 ? '$whole' : '$whole.${frac.toString().padLeft(2, '0')}';
  }

  int? get _floatPiasters {
    final v = double.tryParse(_float.text.trim());
    return v == null || v < 0 ? null : (v * 100).round();
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final setup = widget.setup;
    final canSubmit =
        setup.canOpen &&
        !widget.opening &&
        _terminalId != null &&
        _floatPiasters != null;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: PosCard(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    TintedIcon(
                      icon: Icons.point_of_sale_outlined,
                      color: c.primaryText,
                    ),
                    const SizedBox(width: AppTheme.spacingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.shiftOpenTitle,
                            style: AppTheme.display(t.titleLarge).copyWith(
                              color: c.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            setup.branchName(lang),
                            style: t.bodyMedium?.copyWith(color: c.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingSm),
                Text(
                  l.shiftOpenHint,
                  style: t.bodyMedium?.copyWith(color: c.muted),
                ),
                const SizedBox(height: AppTheme.spacingLg),
                SectionLabel(l.shiftTerminal),
                if (setup.terminals.isEmpty)
                  Text(
                    l.shiftNoTerminals,
                    style: t.bodyMedium?.copyWith(color: c.error),
                  )
                else
                  Wrap(
                    spacing: AppTheme.spacingSm,
                    runSpacing: AppTheme.spacingSm,
                    children: [
                      for (final term in setup.terminals)
                        ChoiceChip(
                          label: Text(term.name(lang)),
                          avatar: const Icon(Icons.tablet_mac_outlined),
                          selected: term.id == _terminalId,
                          onSelected: widget.opening
                              ? null
                              : (_) => setState(() => _terminalId = term.id),
                        ),
                    ],
                  ),
                const SizedBox(height: AppTheme.spacingLg),
                TextField(
                  controller: _float,
                  enabled: !widget.opening,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l.shiftOpeningFloat,
                    helperText: l.shiftOpeningFloatHint,
                    prefixIcon: const Icon(Icons.payments_outlined),
                  ),
                ),
                if (!setup.canOpen) ...[
                  const SizedBox(height: AppTheme.spacingMd),
                  Text(
                    l.shiftNoPermission,
                    style: t.bodyMedium?.copyWith(color: c.error),
                  ),
                ],
                const SizedBox(height: AppTheme.spacingLg),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, AppTheme.touchTarget),
                  ),
                  onPressed: canSubmit
                      ? () => context.read<ShiftCubit>().open(
                          terminalId: _terminalId!,
                          openingFloat: _floatPiasters!,
                        )
                      : null,
                  icon: widget.opening
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Icon(Icons.lock_open_outlined),
                  label: Text(l.shiftOpenAction),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
