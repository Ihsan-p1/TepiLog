import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/auth/presentation/widgets/auth_form.dart';
import 'package:tepilog/l10n/l10n.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AuthForm(
      title: l10n.createAccount,
      line: l10n.createAccountSubtitle,
      submitLabel: l10n.signUp,
      onSubmit: () => ref
          .read(authProvider.notifier)
          .register(
            email: _email.text.trim(),
            password: _password.text,
            username: _username.text.trim(),
          ),
      question: l10n.haveAccountPrompt,
      otherLabel: l10n.signIn,
      onOther: () => context.pushReplacementNamed('login'),
      fields: (submit, _) => [
        TextFormField(
          controller: _username,
          autocorrect: false,
          autofillHints: const [AutofillHints.newUsername],
          textInputAction: TextInputAction.next,
          // The width of the column in the database.
          inputFormatters: [LengthLimitingTextInputFormatter(50)],
          validator: (v) => validateUsername(v, l10n),
          decoration: AppTheme.labelled(l10n.usernameLabel),
        ),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.next,
          validator: (v) => validateEmail(v, l10n),
          decoration: AppTheme.labelled(l10n.emailLabel),
        ),
        PasswordField(
          controller: _password,
          autofillHint: AutofillHints.newPassword,
          helper: l10n.passwordRule,
          validator: (v) => validateNewPassword(v, l10n),
          onSubmit: submit,
        ),
      ],
    );
  }
}
