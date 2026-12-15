import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'auth_form_validators.dart';
import '../routing/app_routes.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmationVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await context.read<AuthProvider>().registerUser(
      fullName: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Registrasi User')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    key: const ValueKey('register-screen'),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Registrasi User',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Registrasi Admin tidak tersedia di aplikasi. '
                        'Akun yang dibuat melalui formulir ini adalah User.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              key: const ValueKey('register-full-name'),
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Nama lengkap',
                              ),
                              validator: (value) =>
                                  AuthFormValidators.requiredText(
                                    value,
                                    'Nama lengkap',
                                  ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              key: const ValueKey('register-email'),
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                              ),
                              validator: AuthFormValidators.email,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              key: const ValueKey('register-phone'),
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Nomor telepon',
                              ),
                              validator: (value) =>
                                  AuthFormValidators.requiredText(
                                    value,
                                    'Nomor telepon',
                                  ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              key: const ValueKey('register-password'),
                              controller: _passwordController,
                              obscureText: !_isPasswordVisible,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: 'Password',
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
                                    _isPasswordVisible
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                ),
                              ),
                              validator: AuthFormValidators.password,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              key: const ValueKey('register-confirm-password'),
                              controller: _confirmPasswordController,
                              obscureText: !_isConfirmationVisible,
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                labelText: 'Konfirmasi password',
                                suffixIcon: IconButton(
                                  tooltip: _isConfirmationVisible
                                      ? 'Sembunyikan password'
                                      : 'Tampilkan password',
                                  onPressed: () {
                                    setState(() {
                                      _isConfirmationVisible =
                                          !_isConfirmationVisible;
                                    });
                                  },
                                  icon: Icon(
                                    _isConfirmationVisible
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                ),
                              ),
                              validator: (value) =>
                                  AuthFormValidators.confirmPassword(
                                    value,
                                    _passwordController.text,
                                  ),
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: 20),
                            FilledButton(
                              key: const ValueKey('register-submit'),
                              onPressed: authProvider.isLoading
                                  ? null
                                  : _submit,
                              child: authProvider.isLoading
                                  ? const CircularProgressIndicator()
                                  : const Text('Daftar sebagai User'),
                            ),
                          ],
                        ),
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
                      if (authProvider.pendingVerification
                          case final pending?) ...[
                        const SizedBox(height: 12),
                        Text('Alamat: ${pending.email}'),
                        TextButton(
                          key: const ValueKey('resend-verification'),
                          onPressed: authProvider.isLoading
                              ? null
                              : authProvider.resendVerificationEmail,
                          child: const Text('Kirim ulang email verifikasi'),
                        ),
                      ],
                      const SizedBox(height: 20),
                      OutlinedButton(
                        key: const ValueKey('back-to-login'),
                        onPressed: () => context.go(AppRoutes.login),
                        child: const Text('Kembali ke Login'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
