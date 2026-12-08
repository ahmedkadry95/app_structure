import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/customer.dart';
import '../cubit/customers_cubit.dart';
import 'pos_common.dart';

/// كود مصر — ثابت دلوقتي، وبعدين يبقى من إعدادات الشركة.
const _countryCode = '+20';

/// بحث عن عميل بالاسم أو الموبايل. بيرجّع العميل اللي اتختار.
Future<Customer?> showCustomerSearch(BuildContext context) =>
    showModalBottomSheet<Customer>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider(
        create: (_) => sl<CustomersCubit>()..search(''),
        child: const _CustomerSearchSheet(),
      ),
    );

/// إضافة عميل جديد على خطوتين. بيرجّع العميل بعد ما يتحفظ.
Future<Customer?> showAddCustomerDialog(
  BuildContext context, {
  String initialPhone = '',
}) => showDialog<Customer>(
  context: context,
  // فيه بيانات بتتكتب — لمسة برّه متقفلوش بالغلط
  barrierDismissible: false,
  builder: (_) => BlocProvider(
    create: (_) => sl<CustomersCubit>(),
    child: _AddCustomerDialog(initialPhone: initialPhone),
  ),
);

class _CustomerSearchSheet extends StatelessWidget {
  const _CustomerSearchSheet();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: SizedBox(
        height: 560,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.spacingLg,
            AppTheme.spacingSm,
            AppTheme.spacingLg,
            AppTheme.spacingMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.posCustomerSearch,
                      style: AppTheme.display(
                        t.titleLarge,
                      ).copyWith(color: c.text, fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final added = await showAddCustomerDialog(context);
                      if (added != null && context.mounted) {
                        Navigator.pop(context, added);
                      }
                    },
                    icon: const Icon(Icons.person_add_alt),
                    label: Text(l.posAddCustomer),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingSm),
              TextField(
                autofocus: true,
                onChanged: context.read<CustomersCubit>().search,
                decoration: InputDecoration(
                  hintText: l.posCustomerSearchHint,
                  prefixIcon: Icon(Icons.search, color: c.muted),
                ),
              ),
              const SizedBox(height: AppTheme.spacingSm),
              Expanded(
                child: BlocBuilder<CustomersCubit, CustomersState>(
                  builder: (context, state) {
                    if (state.results.isEmpty && !state.loading) {
                      return EmptyState(
                        icon: Icons.person_search_outlined,
                        title: l.posNoCustomers,
                      );
                    }
                    return ListView.separated(
                      itemCount: state.results.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: c.border),
                      itemBuilder: (context, i) {
                        final cu = state.results[i];
                        return ListTile(
                          minTileHeight: 64,
                          leading: TintedIcon(
                            icon: Icons.person_outline,
                            color: c.accent,
                            size: 44,
                          ),
                          title: Text(cu.name),
                          subtitle: Text(
                            '\u2066$_countryCode ${cu.phone}\u2069',
                            style: TextStyle(color: c.muted),
                          ),
                          onTap: () => Navigator.pop(context, cu),
                        );
                      },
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

class _AddCustomerDialog extends StatefulWidget {
  final String initialPhone;

  const _AddCustomerDialog({required this.initialPhone});

  @override
  State<_AddCustomerDialog> createState() => _AddCustomerDialogState();
}

class _AddCustomerDialogState extends State<_AddCustomerDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController();
  late final _phone = TextEditingController(text: widget.initialPhone);
  final _address = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _birthday;
  DateTime? _anniversary;
  int _step = 0;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// بيشيل الصفر اللي في الأول لو الكاشير كتبه (01012345678 → 1012345678).
  String get _normalizedPhone {
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    return digits.startsWith('0') ? digits.substring(1) : digits;
  }

  Future<void> _next() async {
    if (_step == 0) {
      if (_formKey.currentState?.validate() ?? false) setState(() => _step = 1);
      return;
    }
    setState(() => _saving = true);
    final saved = await context.read<CustomersCubit>().add(
      Customer(
        id: '',
        name: _name.text.trim(),
        phone: _normalizedPhone,
        birthday: _birthday,
        anniversary: _anniversary,
        address: _address.text.trim(),
        notes: _notes.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved != null) Navigator.pop(context, saved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          child: Form(
            key: _formKey,
            // الخطأ بيختفي أول ما الكاشير يصلّح الخانة
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    TintedIcon(icon: Icons.person_add_alt, color: c.primary),
                    const SizedBox(width: AppTheme.spacingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.posAddCustomer,
                            style: AppTheme.display(t.titleLarge).copyWith(
                              color: c.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            l.posStepOf(_step + 1, 2),
                            style: t.bodySmall?.copyWith(color: c.muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l.posClose,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingMd),
                // مؤشر الخطوات
                Row(
                  children: [
                    for (var i = 0; i < 2; i++) ...[
                      if (i > 0) const SizedBox(width: AppTheme.spacingXs),
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 4,
                          decoration: BoxDecoration(
                            color: i <= _step ? c.primary : c.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppTheme.spacingLg),
                if (_step == 0) ..._stepOne(context) else ..._stepTwo(context),
                const SizedBox(height: AppTheme.spacingLg),
                Row(
                  children: [
                    if (_step == 1)
                      TextButton(
                        onPressed: () => setState(() => _step = 0),
                        child: Text(l.posBack),
                      ),
                    const Spacer(),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(110, 52),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(l.posCancel),
                    ),
                    const SizedBox(width: AppTheme.spacingSm),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(140, 52),
                      ),
                      onPressed: _saving ? null : _next,
                      child: Text(_step == 0 ? l.posNext : l.posSave),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _stepOne(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    return [
      TextFormField(
        controller: _name,
        autofocus: true,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(labelText: l.posCustomerFullName),
        validator: (v) => (v ?? '').trim().isEmpty ? l.posNameRequired : null,
      ),
      const SizedBox(height: AppTheme.spacingMd),
      // الموبايل دايماً LTR حتى في العربي
      Directionality(
        textDirection: TextDirection.ltr,
        child: TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(11),
          ],
          decoration: InputDecoration(
            labelText: l.posCustomerPhone,
            hintText: '10 1234 5678',
            prefixIcon: Container(
              width: 72,
              alignment: Alignment.center,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: c.border)),
              ),
              child: Text(
                _countryCode,
                style: TextStyle(color: c.text, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          validator: (_) {
            final p = _normalizedPhone;
            return p.length == 10 && p.startsWith('1')
                ? null
                : l.posPhoneInvalid;
          },
        ),
      ),
      const SizedBox(height: AppTheme.spacingMd),
      Row(
        children: [
          Expanded(
            child: _DateField(
              label: l.posCustomerBirthday,
              value: _birthday,
              onChanged: (d) => setState(() => _birthday = d),
            ),
          ),
          const SizedBox(width: AppTheme.spacingSm + 4),
          Expanded(
            child: _DateField(
              label: l.posCustomerAnniversary,
              value: _anniversary,
              onChanged: (d) => setState(() => _anniversary = d),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _stepTwo(BuildContext context) {
    final l = context.l10n;
    return [
      TextField(
        controller: _address,
        minLines: 2,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: '${l.posCustomerAddress} (${l.posOptional})',
        ),
      ),
      const SizedBox(height: AppTheme.spacingMd),
      TextField(
        controller: _notes,
        minLines: 2,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: '${l.posCustomerNotes} (${l.posOptional})',
        ),
      ),
    ];
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  const _DateField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final v = value;
    return InkWell(
      borderRadius: BorderRadius.circular(AppTheme.radius),
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: v ?? DateTime(now.year - 25),
          firstDate: DateTime(1920),
          lastDate: now,
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: '$label (${l.posOptional})',
          suffixIcon: v == null
              ? Icon(Icons.event_outlined, color: c.muted)
              : IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => onChanged(null),
                ),
        ),
        child: Text(
          v == null
              ? '—'
              : MaterialLocalizations.of(context).formatMediumDate(v),
          style: TextStyle(color: v == null ? c.muted : c.text),
        ),
      ),
    );
  }
}
