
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
  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _darkBurgundy = Color(0xFF43091F);
  static const Color _background = Color(0xFFFAF8F9);
  static const Color _textDark = Color(0xFF292329);
  static const Color _textGrey = Color(0xFF817981);
  static const Color _border = Color(0xFFE9E1E5);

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
      labelStyle: const TextStyle(
        color: _textGrey,
        fontSize: 14,
      ),
      floatingLabelStyle: const TextStyle(
        color: _burgundy,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: const Icon(
        Icons.lock_outline_rounded,
        color: _burgundy,
        size: 21,
      ),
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
              ? Icons.visibility_off_rounded
              : Icons.visibility_rounded,
          color: _burgundy,
          size: 21,
        ),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 19,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: _burgundy,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildFeedback({
    required String message,
    required bool isSuccess,
  }) {
    final color = isSuccess
        ? const Color(0xFF21845A)
        : const Color(0xFFD14343);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isSuccess
                ? Icons.check_circle_outline_rounded
                : Icons.error_outline_rounded,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontSize: 13,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: _darkBurgundy,
          ),
        ),
        title: const Text(
          'Ubah Password',
          style: TextStyle(
            color: _darkBurgundy,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  key: const ValueKey('change-password-screen'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _burgundy.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.lock_reset_rounded,
                        color: _burgundy,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Perbarui Password',
                      style: TextStyle(
                        color: _textDark,
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Gunakan password baru untuk menjaga keamanan akun Anda.',
                      style: TextStyle(
                        color: _textGrey,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 30),

                    TextFormField(
                      key: const ValueKey('change-password-current'),
                      controller: _currentPasswordController,
                      obscureText: !_isPasswordVisible,
                      decoration: _passwordDecoration('Password lama'),
                      validator: AuthFormValidators.currentPassword,
                    ),
                    const SizedBox(height: 18),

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
                    const SizedBox(height: 18),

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
                    const SizedBox(height: 28),

                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        key: const ValueKey('change-password-submit'),
                        onPressed: authProvider.isLoading ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: _burgundy,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              _burgundy.withValues(alpha: 0.5),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: authProvider.isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text(
                                'Ubah Password',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    if (authProvider.errorMessage case final message?) ...[
                      const SizedBox(height: 18),
                      _buildFeedback(
                        message: message,
                        isSuccess: false,
                      ),
                    ],

                    if (authProvider.successMessage case final message?) ...[
                      const SizedBox(height: 18),
                      _buildFeedback(
                        message: message,
                        isSuccess: true,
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
