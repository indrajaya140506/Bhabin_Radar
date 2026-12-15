import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import 'auth_form_validators.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await context.read<AuthProvider>().changePassword(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
    );
    if (!mounted) {
      return;
    }
    if (context.read<AuthProvider>().errorMessage == null) {
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmationController.clear();
    }
  }

  InputDecoration _passwordDecoration(String label) {
    return InputDecoration(
      labelText: label,
      suffixIcon: IconButton(
        tooltip: _isPasswordVisible
            ? 'Sembunyikan password'
            : 'Tampilkan password',
        onPressed: () {
          setState(() {
            _isPasswordVisible = !_isPasswordVisible;
          });
        },
        icon: Icon(
          _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Password')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  key: const ValueKey('change-password-screen'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const ValueKey('change-password-current'),
                      controller: _currentPasswordController,
                      obscureText: !_isPasswordVisible,
                      decoration: _passwordDecoration('Password lama'),
                      validator: AuthFormValidators.currentPassword,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('change-password-new'),
                      controller: _newPasswordController,
                      obscureText: !_isPasswordVisible,
                      decoration: _passwordDecoration('Password baru'),
                      validator: (value) => AuthFormValidators.newPassword(
                        value,
                        _currentPasswordController.text,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('change-password-confirm'),
                      controller: _confirmationController,
                      obscureText: !_isPasswordVisible,
                      decoration: _passwordDecoration(
                        'Konfirmasi password baru',
                      ),
                      validator: (value) =>
                          AuthFormValidators.confirmNewPassword(
                            value,
                            _newPasswordController.text,
                          ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      key: const ValueKey('change-password-submit'),
                      onPressed: authProvider.isLoading ? null : _submit,
                      child: authProvider.isLoading
                          ? const CircularProgressIndicator()
                          : const Text('Ubah Password'),
                    ),
                    if (authProvider.errorMessage case final message?) ...[
                      const SizedBox(height: 16),
                      Text(
                        message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    if (authProvider.successMessage case final message?) ...[
                      const SizedBox(height: 16),
                      Text(
                        message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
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
