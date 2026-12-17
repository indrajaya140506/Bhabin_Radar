import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/screens/auth_form_validators.dart';
import '../providers/user_profile_provider.dart';

class UserChangePasswordScreen extends StatefulWidget {
  const UserChangePasswordScreen({super.key});

  @override
  State<UserChangePasswordScreen> createState() =>
      _UserChangePasswordScreenState();
}

class _UserChangePasswordScreenState extends State<UserChangePasswordScreen> {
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
    final succeeded = await context.read<UserProfileProvider>().changePassword(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
    );
    if (!mounted) {
      return;
    }
    if (succeeded) {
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
    final provider = context.watch<UserProfileProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Password User')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  key: const ValueKey('user-change-password-screen'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const ValueKey('user-change-password-current'),
                      controller: _currentPasswordController,
                      obscureText: !_isPasswordVisible,
                      decoration: _passwordDecoration('Password lama'),
                      validator: AuthFormValidators.currentPassword,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('user-change-password-new'),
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
                      key: const ValueKey('user-change-password-confirm'),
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
                      key: const ValueKey('user-change-password-submit'),
                      onPressed: provider.isChangingPassword ? null : _submit,
                      child: provider.isChangingPassword
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Ubah Password'),
                    ),
                    if (provider.errorMessage case final message?) ...[
                      const SizedBox(height: 16),
                      Text(
                        message,
                        key: const ValueKey('user-change-password-error'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    if (provider.successMessage case final message?) ...[
                      const SizedBox(height: 16),
                      Text(
                        message,
                        key: const ValueKey('user-change-password-success'),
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
