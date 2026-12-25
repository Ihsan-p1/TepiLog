import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/auth/presentation/widgets/auth_form.dart';
import 'package:tepilog/l10n/l10n.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AuthForm(
      title: l10n.signIn,
      line: l10n.signInSubtitle,
      submitLabel: l10n.signIn,
      onSubmit: () => ref
          .read(authProvider.notifier)
          .login(email: _email.text.trim(), password: _password.text),
      question: l10n.noAccountPrompt,
      otherLabel: l10n.signUp,
      onOther: () => context.pushReplacementNamed('register'),
      fields: (submit, refused) => [
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          autofillHints: const [AutofillHints.username, AutofillHints.email],
          textInputAction: TextInputAction.next,
          validator: (v) => validateEmail(v, l10n),
          decoration: AppTheme.labelled(l10n.emailLabel),
        ),
        PasswordField(
          controller: _password,
          autofillHint: AutofillHints.password,
          validator: (v) => (v ?? '').isEmpty ? l10n.passwordRequired : null,
          onSubmit: submit,
          refused: refused,
        ),
      ],
    );
  }
}
