import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:task_manager/domain/repositories/auth_repository.dart';
import 'package:task_manager/domain/value_objects/student_email.dart';
import 'package:task_manager/presentation/providers.dart';
import 'package:task_manager/presentation/routing/app_router.dart';
import 'package:task_manager/presentation/theme/app_ui.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscurePassword = true;
  String? _formError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthShell(
        heading: 'Sign in',
        subtitle: 'Use your WILP email (@${StudentEmail.domain})',
        child: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (_formError != null) ...<Widget>[
                FormErrorBanner(message: _formError!),
                const SizedBox(height: 16),
              ],
              TextFormField(
                key: const Key('email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const <String>[AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'you@wilp.bits-pilani.ac.in',
                  prefixIcon: Icon(Icons.alternate_email_outlined),
                ),
                validator: (s) {
                  if (s == null || s.trim().isEmpty) {
                    return 'Email is required';
                  }
                  if (StudentEmail.tryParse(s) == null) {
                    return 'WILP address only (@${StudentEmail.domain})';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('password'),
                controller: _password,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (!_busy) {
                    _submit();
                  }
                },
                autofillHints: const <String>[AutofillHints.password],
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword ? 'Show' : 'Hide',
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (s) {
                  if (s == null || s.isEmpty) {
                    return 'Password is required';
                  }
                  if (s.length < 6) {
                    return 'At least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('signIn'),
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                        ),
                      )
                    : const Text('Sign in'),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: _busy
                      ? null
                      : () {
                          context.push(kRouteRegister);
                        },
                  child: const Text("Don't have an account?  Register"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() {
      _formError = null;
    });
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    final email = StudentEmail.tryParse(_email.text);
    if (email == null) {
      setState(() {
        _formError = 'That email is not a valid WILP address';
      });
      return;
    }
    setState(() {
      _busy = true;
    });
    try {
      await ref.read(authRepositoryProvider).signIn(
            email,
            _password.text,
          );
      ref.read(appAuthStateProvider).markLoggedIn();
    } on AuthException catch (e) {
      setState(() {
        _formError = e.userMessage;
      });
    } catch (_) {
      setState(() {
        _formError = 'Something went wrong. Try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }
}
