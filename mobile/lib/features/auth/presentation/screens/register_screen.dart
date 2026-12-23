import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/features/auth/presentation/widgets/auth_form.dart';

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
    return AuthForm(
      title: 'Buat akun',
      line: 'Untuk mengunggah dan menyimpan tempat',
      submitLabel: 'Daftar',
      onSubmit: () => ref
          .read(authProvider.notifier)
          .register(
            email: _email.text.trim(),
            password: _password.text,
            username: _username.text.trim(),
          ),
      question: 'Sudah punya akun?',
      otherLabel: 'Masuk',
      onOther: () => context.pushReplacementNamed('login'),
      fields: (submit, _) => [
        TextFormField(
          controller: _username,
          autocorrect: false,
          autofillHints: const [AutofillHints.newUsername],
          textInputAction: TextInputAction.next,
          // The width of the column in the database.
          inputFormatters: [LengthLimitingTextInputFormatter(50)],
          validator: validateUsername,
          decoration: AppTheme.labelled('Nama pengguna'),
        ),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.next,
          validator: validateEmail,
          decoration: AppTheme.labelled('Email'),
        ),
        PasswordField(
          controller: _password,
          autofillHint: AutofillHints.newPassword,
          helper: 'Minimal 8 karakter, dengan huruf dan angka.',
          validator: validateNewPassword,
          onSubmit: submit,
        ),
      ],
    );
  }
}
