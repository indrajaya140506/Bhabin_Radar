import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import 'auth_form_validators.dart';

class ChangeEmailScreen extends StatefulWidget {
  const ChangeEmailScreen({super.key});

  @override
  State<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends State<ChangeEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _confirmationController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await context.read<AuthProvider>().requestEmailChange(
      _emailController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Email')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  key: const ValueKey('change-email-screen'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Email saat ini: ${authProvider.profile?.email ?? ''}',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('change-email-new'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Email baru',
                      ),
                      validator: AuthFormValidators.email,
                      onChanged: (_) => _formKey.currentState?.validate(),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('change-email-confirm'),
                      controller: _confirmationController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Konfirmasi email baru',
                      ),
                      validator: (value) => AuthFormValidators.confirmEmail(
                        value,
                        _emailController.text,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      key: const ValueKey('change-email-submit'),
                      onPressed: authProvider.isLoading ? null : _submit,
                      child: authProvider.isLoading
                          ? const CircularProgressIndicator()
                          : const Text('Kirim permintaan verifikasi'),
                    ),
                    if (authProvider.pendingEmailChange case final email?) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Menunggu verifikasi untuk $email. '
                        'Email lama tetap aktif sampai perubahan dikonfirmasi.',
                      ),
                    ],
                    if (authProvider.errorMessage case final message?) ...[
                      const SizedBox(height: 16),
                      Text(
                        message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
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
