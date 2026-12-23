import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/auth/presentation/widgets/auth_form.dart';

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
    return AuthForm(
      title: 'Masuk',
      line: 'Lanjutkan arsip fotomu',
      submitLabel: 'Masuk',
      onSubmit: () => ref
          .read(authProvider.notifier)
          .login(email: _email.text.trim(), password: _password.text),
      question: 'Belum punya akun?',
      otherLabel: 'Daftar',
      onOther: () => context.pushReplacementNamed('register'),
      fields: (submit, refused) => [
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          autofillHints: const [AutofillHints.username, AutofillHints.email],
          textInputAction: TextInputAction.next,
          validator: validateEmail,
          decoration: AppTheme.labelled('Email'),
        ),
        PasswordField(
          controller: _password,
          autofillHint: AutofillHints.password,
          validator: (v) => (v ?? '').isEmpty ? 'Kata sandi wajib diisi.' : null,
          onSubmit: submit,
          refused: refused,
        ),
      ],
    );
  }
}
