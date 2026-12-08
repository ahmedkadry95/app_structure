import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/failure_l10n.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/brand_colors.dart';
import '../cubit/company_cubit.dart';
import '../cubit/company_state.dart';
import '../widgets/auth_layout.dart';

/// أول شاشة على الجهاز: كود الشركة. السيرفر بيأكد إنه موجود، وبعدها بيتحفظ
/// والراوتر بينقل لشاشة الدخول لوحده. مابتظهرش تاني غير بـ "تغيير الكود".
class CompanyCodeScreen extends StatefulWidget {
  const CompanyCodeScreen({super.key});

  @override
  State<CompanyCodeScreen> createState() => _CompanyCodeScreenState();
}

class _CompanyCodeScreenState extends State<CompanyCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<CompanyCubit>().check(_codeController.text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final l = context.l10n;

    return Scaffold(
      backgroundColor: c.background,
      body: BlocConsumer<CompanyCubit, CompanyState>(
        listenWhen: (_, current) => current is CompanyError,
        listener: (context, state) {
          if (state is CompanyError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.failure.localize(context)),
                  backgroundColor: c.error,
                ),
              );
          }
        },
        builder: (context, state) {
          final isLoading = state is CompanyChecking;
          return AuthLayout(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthHeader(
                    title: l.companyTitle,
                    subtitle: l.companySubtitle,
                  ),
                  TextFormField(
                    controller: _codeController,
                    enabled: !isLoading,
                    autofocus: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.done,
                    textDirection: TextDirection.ltr,
                    onFieldSubmitted: (_) => isLoading ? null : _submit(),
                    decoration: InputDecoration(
                      labelText: l.loginCompany,
                      prefixIcon: const Icon(Icons.storefront_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l.loginCompanyRequired
                        : null,
                  ),
                  const SizedBox(height: 24),
                  AuthSubmitButton(
                    label: l.companyContinue,
                    isLoading: isLoading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
