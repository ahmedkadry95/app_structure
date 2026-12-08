import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/failure_l10n.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/company.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../cubit/company_cubit.dart';
import '../widgets/auth_layout.dart';

/// الدخول على الشركة المحفوظة على الجهاز: اسم المستخدم وكلمة المرور بس.
/// الشركة ظاهرة فوق، ومعاها "تغيير الكود" اللي بيرجع لأول شاشة.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().login(
      username: _usernameController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.brand;

    return Scaffold(
      backgroundColor: c.background,
      body: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (_, current) => current is AuthError,
        listener: (context, state) {
          if (state is AuthError) {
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
        builder: (context, state) =>
            AuthLayout(child: _form(context, isLoading: state is AuthLoading)),
      ),
    );
  }

  Widget _form(BuildContext context, {required bool isLoading}) {
    final l = context.l10n;
    final company = context.read<CompanyCubit>().saved;

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeader(title: l.loginWelcome, subtitle: l.loginSubtitle),
          if (company != null) ...[
            _CompanyCard(company: company, enabled: !isLoading),
            const SizedBox(height: AppTheme.spacingMd),
          ],
          TextFormField(
            controller: _usernameController,
            enabled: !isLoading,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: l.loginUsername,
              prefixIcon: const Icon(Icons.person_outline),
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? l.loginUsernameRequired
                : null,
          ),
          const SizedBox(height: AppTheme.spacingMd),
          TextFormField(
            controller: _passwordController,
            enabled: !isLoading,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => isLoading ? null : _submit(),
            decoration: InputDecoration(
              labelText: l.loginPassword,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (v) =>
                (v == null || v.isEmpty) ? l.loginPasswordRequired : null,
          ),
          const SizedBox(height: AppTheme.spacingLg),
          AuthSubmitButton(
            label: l.loginSubmit,
            isLoading: isLoading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

/// الشركة المسجّل لها الجهاز، وزرار تغيير الكود.
class _CompanyCard extends StatelessWidget {
  final Company company;
  final bool enabled;

  const _CompanyCard({required this.company, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppTheme.spacingMd,
        AppTheme.spacingSm,
        AppTheme.spacingXs,
        AppTheme.spacingSm,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Row(
        children: [
          Icon(Icons.storefront_outlined, color: c.muted),
          const SizedBox(width: AppTheme.spacingSm + 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  company.name(lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleMedium?.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  company.code,
                  textDirection: TextDirection.ltr,
                  style: t.bodySmall?.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: enabled
                ? () => context.read<CompanyCubit>().forget()
                : null,
            child: Text(l.companyChange),
          ),
        ],
      ),
    );
  }
}
