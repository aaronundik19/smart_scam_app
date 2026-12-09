import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../main_shell.dart';
import 'register_screen.dart';

/// Prototype page 2.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _openApp() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
      (_) => false,
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final app = AppStateScope.read(context);
    try {
      await app.login(_identifier.text, _password.text);
      if (mounted) _openApp();
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    }
  }

  Future<void> _continueAsGuest() async {
    await AppStateScope.read(context).continueAsGuest();
    if (mounted) _openApp();
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'This field is required' : null;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Welcome Back!',
      showBack: false,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FieldLabel('Email / Student ID'),
              TextFormField(
                controller: _identifier,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                decoration:
                    const InputDecoration(hintText: 'Enter your email or ID'),
                validator: _required,
              ),
              const SizedBox(height: 20),
              const FieldLabel('Password'),
              TextFormField(
                controller: _password,
                obscureText: true,
                textInputAction: TextInputAction.done,
                decoration:
                    const InputDecoration(hintText: 'Enter your password'),
                validator: _required,
                onFieldSubmitted: (_) => _login(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: AppColors.danger)),
              ],
              const SizedBox(height: 28),
              ElevatedButton(onPressed: _login, child: const Text('Login')),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
                ),
                child: const Text('Register'),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: _continueAsGuest,
                  child: const Text(
                    'Continue as Guest',
                    style: TextStyle(decoration: TextDecoration.underline),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your data is secure; messages are not stored.',
                textAlign: TextAlign.center,
                style: noteStyle,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
