import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tepilog/app/theme.dart';
import 'package:tepilog/features/auth/presentation/providers/auth_provider.dart';
import 'package:tepilog/l10n/l10n.dart';

/// The same rules as backend/src/utils/validators.js, so the form says it
/// before the server does.
String? validateEmail(String? value, [AppLocalizations? l10n]) {
  final t = l10n ?? defaultL10n;
  final email = value?.trim() ?? '';
  if (email.isEmpty) return t.emailRequired;
  return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email) ? null : t.emailInvalid;
}

String? validateNewPassword(String? value, [AppLocalizations? l10n]) {
  final password = value ?? '';
  final strong =
      password.length >= 8 &&
      password.contains(RegExp('[A-Za-z]')) &&
      password.contains(RegExp('[0-9]'));
  return strong ? null : (l10n ?? defaultL10n).passwordRule;
}

/// The question on the way to the other form is quiet; its answer is not.
Widget otherFormLabel(BuildContext context, String question, String answer, {Color? quiet}) =>
    Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$question ',
            style: TextStyle(color: quiet ?? Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          TextSpan(text: answer),
        ],
      ),
      textAlign: TextAlign.center,
    );

String? validateUsername(String? value, [AppLocalizations? l10n]) =>
    (value?.trim().length ?? 0) >= 3 ? null : (l10n ?? defaultL10n).usernameRule;

/// The page around the sign-in and sign-up fields: way back, title, the
/// server's answer, the button and a link to the other form.
class AuthForm extends ConsumerStatefulWidget {
  const AuthForm({
    super.key,
    required this.title,
    required this.line,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    required this.question,
    required this.otherLabel,
    required this.onOther,
  });

  final String title;
  final String line;

  /// Gets the submit callback, for the last field's keyboard action, and the
  /// server's answer when it refused the email and password.
  final List<Widget> Function(VoidCallback submit, String? refused) fields;
  final String submitLabel;
  final VoidCallback onSubmit;
  final String question;
  final String otherLabel;
  final VoidCallback onOther;

  @override
  ConsumerState<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<AuthForm> {
  final _form = GlobalKey<FormState>();

  // An error left by the other form, or by an ended session, is not ours.
  bool _sent = false;
  bool _checked = false;

  void _submit() {
    if (ref.read(authProvider).status == AuthStatus.loading) return;
    setState(() => _checked = true);
    final mistakes = _form.currentState!.validateGranularly();
    if (mistakes.isNotEmpty) return _focusOn(mistakes.first);
    FocusScope.of(context).unfocus();
    setState(() => _sent = true);
    widget.onSubmit();
  }

  void _focusOn(FormFieldState<Object?> field) {
    for (final node in FocusScope.of(context).traversalDescendants) {
      if (node.context?.findAncestorStateOfType<FormFieldState<String>>() == field) {
        return node.requestFocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = ref.watch(authProvider);
    final busy = auth.status == AuthStatus.loading;
    final rawError = _sent && !busy ? auth.error : null;
    final error = rawError == null ? null : localizeError(rawError, l10n);
    final refused = auth.wrongCredentials ? error : null;
    // Now the password manager may save what was typed, and only now.
    ref.listen(authProvider.select((s) => s.status), (_, status) {
      if (_sent && status == AuthStatus.authenticated) TextInput.finishAutofillContext();
    });
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.brightness == Brightness.light
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Form(
              key: _form,
              autovalidateMode: _checked
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              // The answer was about what was sent, not about what is typed now.
              onChanged: () {
                if (_sent && !busy) setState(() => _sent = false);
              },
              child: AutofillGroup(
                onDisposeAction: AutofillContextAction.cancel,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: IconButton(
                        tooltip: l10n.back,
                        style: IconButton.styleFrom(
                          backgroundColor: scheme.surfaceContainer,
                          foregroundColor: scheme.onSurface,
                          fixedSize: const Size.square(48),
                        ),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      header: true,
                      child: Text(widget.title, style: theme.textTheme.displaySmall),
                    ),
                    const SizedBox(height: 6),
                    Text(widget.line, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 22),
                    for (final field in widget.fields(_submit, refused)) ...[
                      field,
                      const SizedBox(height: 10),
                    ],
                    if (error != null && refused == null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            error,
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
                          ),
                        ),
                      ),
                    const SizedBox(height: 6),
                    FilledButton(
                      style: busy ? AppTheme.busyButton(scheme) : null,
                      onPressed: busy ? null : _submit,
                      child: busy
                          ? SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                semanticsLabel: l10n.processing,
                                color: scheme.onSurface,
                              ),
                            )
                          : Text(widget.submitLabel),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
                      onPressed: busy ? null : widget.onOther,
                      child: otherFormLabel(context, widget.question, widget.otherLabel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A password that can be shown, so it does not have to be typed twice.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.validator,
    required this.onSubmit,
    required this.autofillHint,
    this.helper,
    this.refused,
  });

  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final VoidCallback onSubmit;
  final String autofillHint;
  final String? helper;

  /// Why the server did not take it.
  final String? refused;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;
  final _focus = FocusNode();
  late final AppLifecycleListener _app;

  @override
  void initState() {
    super.initState();
    // Before the phone takes its picture for the list of recent apps.
    _app = AppLifecycleListener(onInactive: () => setState(() => _hidden = true));
  }

  @override
  void didUpdateWidget(PasswordField old) {
    super.didUpdateWidget(old);
    // Refused: the next thing to do is to type it again.
    if (widget.refused != null && old.refused == null) _focus.requestFocus();
  }

  @override
  void dispose() {
    _focus.dispose();
    _app.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextFormField(
      controller: widget.controller,
      focusNode: _focus,
      obscureText: _hidden,
      autocorrect: false,
      enableSuggestions: false,
      // Shown, it is plain text to the keyboard, which would learn it.
      enableIMEPersonalizedLearning: false,
      autofillHints: [widget.autofillHint],
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => widget.onSubmit(),
      validator: widget.validator,
      decoration: AppTheme.labelled(l10n.passwordLabel).copyWith(
        helperText: widget.helper,
        helperMaxLines: 3,
        errorText: widget.refused,
        errorMaxLines: 3,
        suffixIcon: IconButton(
          tooltip: _hidden ? l10n.showPassword : l10n.hidePassword,
          icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
    );
  }
}
