import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/failure_l10n.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_layout.dart';

/// بعد الدخول بكلمة مرور مؤقتة (موظف جديد، أو المدير غيّرها له): لازم
/// يختار كلمة مرور جديدة قبل أي حاجة — السيرفر نفسه رافض أي طلب تاني لحد
/// ما تتغير. بعد الحفظ الراوتر بيدخل على نقطة البيع لوحده.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  /// نفس قاعدة السيرفر (`ChangePasswordCommand`): 10 على الأقل، حروف وأرقام.
  static const minLength = 10;

  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit(bool askCurrent) {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().changePassword(
      newPassword: _newController.text,
      currentPassword: askCurrent ? _currentController.text : null,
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
    final c = context.brand;
    final t = Theme.of(context).textTheme;
    // المؤقتة اللي اتكتبت في الدخول في الذاكرة؛ لو التطبيق اتقفل بنطلبها.
    final askCurrent = !context.read<AuthCubit>().knowsCurrentPassword;

    InputDecoration field(String label, IconData icon) => InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: IconButton(
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeader(
            title: l.passwordChangeTitle,
            subtitle: l.passwordChangeSubtitle,
          ),
          if (askCurrent) ...[
            TextFormField(
              controller: _currentController,
              enabled: !isLoading,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              decoration: field(l.passwordCurrent, Icons.lock_clock_outlined),
              validator: (v) =>
                  (v == null || v.isEmpty) ? l.loginPasswordRequired : null,
            ),
            const SizedBox(height: AppTheme.spacingMd),
          ],
          TextFormField(
            controller: _newController,
            enabled: !isLoading,
            obscureText: _obscure,
            textInputAction: TextInputAction.next,
            decoration: field(l.passwordNew, Icons.lock_outline),
            validator: (v) {
              final value = v ?? '';
              final strong =
                  value.length >= minLength &&
                  value.contains(RegExp(r'\p{L}', unicode: true)) &&
                  value.contains(RegExp(r'\d'));
              return strong ? null : l.passwordRule;
            },
          ),
          const SizedBox(height: AppTheme.spacingXs),
          Text(l.passwordRule, style: t.bodySmall?.copyWith(color: c.muted)),
          const SizedBox(height: AppTheme.spacingMd),
          TextFormField(
            controller: _confirmController,
            enabled: !isLoading,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => isLoading ? null : _submit(askCurrent),
            decoration: field(l.passwordConfirm, Icons.lock_reset_outlined),
            validator: (v) =>
                v == _newController.text ? null : l.passwordMismatch,
          ),
          const SizedBox(height: AppTheme.spacingLg),
          AuthSubmitButton(
            label: l.passwordSave,
            isLoading: isLoading,
            onPressed: () => _submit(askCurrent),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          TextButton(
            onPressed: isLoading
                ? null
                : () => context.read<AuthCubit>().logout(),
            child: Text(l.homeLogout),
          ),
        ],
      ),
    );
  }
}
