import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'auth_form_validators.dart';
import '../routing/app_routes.dart';
import '../../features/auth/models/registration_email.dart';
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
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isLoading) {
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final normalizedEmail = RegistrationEmail.normalize(_emailController.text);
    _emailController.value = TextEditingValue(
      text: normalizedEmail,
      selection: TextSelection.collapsed(offset: normalizedEmail.length),
    );
    await authProvider.registerUser(
      fullName: _nameController.text,
      email: normalizedEmail,
      phone: _phoneController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    const burgundy = Color(0xFF4B001C);
    const background = Color(0xFFFCFBFB);
    const borderColor = Color(0xFFE3D8DC);
    const mutedText = Color(0xFF6B5B61);
    const fontFamily = 'SF Pro Display';

    InputDecoration buildInputDecoration({
      required String label,
      required IconData prefixIcon,
      Widget? suffixIcon,
    }) {
      return InputDecoration(
        hintText: label,
        hintStyle: const TextStyle(
          fontFamily: fontFamily,
          color: mutedText,
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: Icon(prefixIcon, color: mutedText, size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: burgundy, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 1.2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 1.5,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          Positioned(
            top: -110,
            left: -70,
            right: 40,
            child: Container(
              height: 300,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(220),
                  bottomRight: Radius.circular(260),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.55, 1.0],
                  colors: [
                    burgundy.withValues(alpha: 0.72),
                    burgundy.withValues(alpha: 0.28),
                    background.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 12, top: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      key: const ValueKey('back-to-login'),
                      tooltip: 'Kembali ke Masuk',
                      onPressed: () => context.go(AppRoutes.login),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: Color(0xFF1A0E12),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 12,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          key: const ValueKey('register-screen'),
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Buat Akun',
                              style: TextStyle(
                                fontFamily: fontFamily,
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                                color: Color(0xFF1A0E12),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Text(
                                  'Sudah punya akun? ',
                                  style: TextStyle(
                                    fontFamily: fontFamily,
                                    fontSize: 14,
                                    color: mutedText,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => context.go(AppRoutes.login),
                                  child: const Text(
                                    'Masuk',
                                    style: TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: burgundy,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  TextFormField(
                                    key: const ValueKey('register-full-name'),
                                    controller: _nameController,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    textInputAction: TextInputAction.next,
                                    style: const TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: 15,
                                    ),
                                    decoration: buildInputDecoration(
                                      label: 'Nama lengkap',
                                      prefixIcon: Icons.person_outline_rounded,
                                    ),
                                    validator: (value) =>
                                        AuthFormValidators.requiredText(
                                          value,
                                          'Nama lengkap',
                                        ),
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    key: const ValueKey('register-email'),
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autocorrect: false,
                                    style: const TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: 15,
                                    ),
                                    decoration: buildInputDecoration(
                                      label: 'Email',
                                      prefixIcon: Icons.mail_outline_rounded,
                                    ),
                                    validator:
                                        AuthFormValidators.registrationEmail,
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    key: const ValueKey('register-phone'),
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    textInputAction: TextInputAction.next,
                                    style: const TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: 15,
                                    ),
                                    decoration: buildInputDecoration(
                                      label: 'Nomor telepon',
                                      prefixIcon: Icons.phone_outlined,
                                    ),
                                    validator: (value) =>
                                        AuthFormValidators.requiredText(
                                          value,
                                          'Nomor telepon',
                                        ),
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    key: const ValueKey('register-password'),
                                    controller: _passwordController,
                                    obscureText: !_isPasswordVisible,
                                    textInputAction: TextInputAction.next,
                                    style: const TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: 15,
                                    ),
                                    decoration: buildInputDecoration(
                                      label: 'Kata sandi',
                                      prefixIcon: Icons.lock_outline_rounded,
                                      suffixIcon: IconButton(
                                        tooltip: _isPasswordVisible
                                            ? 'Sembunyikan kata sandi'
                                            : 'Tampilkan kata sandi',
                                        onPressed: () {
                                          setState(() {
                                            _isPasswordVisible =
                                                !_isPasswordVisible;
                                          });
                                        },
                                        icon: Icon(
                                          _isPasswordVisible
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: mutedText,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                    validator: AuthFormValidators.password,
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    key: const ValueKey(
                                      'register-confirm-password',
                                    ),
                                    controller: _confirmPasswordController,
                                    obscureText: !_isConfirmationVisible,
                                    textInputAction: TextInputAction.done,
                                    style: const TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: 15,
                                    ),
                                    decoration: buildInputDecoration(
                                      label: 'Konfirmasi kata sandi',
                                      prefixIcon: Icons.lock_outline_rounded,
                                      suffixIcon: IconButton(
                                        tooltip: _isConfirmationVisible
                                            ? 'Sembunyikan kata sandi'
                                            : 'Tampilkan kata sandi',
                                        onPressed: () {
                                          setState(() {
                                            _isConfirmationVisible =
                                                !_isConfirmationVisible;
                                          });
                                        },
                                        icon: Icon(
                                          _isConfirmationVisible
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: mutedText,
                                          size: 20,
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
                                  const SizedBox(height: 24),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: FilledButton(
                                      key: const ValueKey('register-submit'),
                                      onPressed: authProvider.isLoading
                                          ? null
                                          : _submit,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: burgundy,
                                        foregroundColor: Colors.white,
                                        disabledBackgroundColor: burgundy
                                            .withValues(alpha: 0.6),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 26,
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            28,
                                          ),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: authProvider.isLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  'Daftar',
                                                  style: TextStyle(
                                                    fontFamily: fontFamily,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                                Icon(
                                                  Icons.arrow_forward_rounded,
                                                  size: 18,
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (authProvider.errorMessage
                                case final message?) ...[
                              const SizedBox(height: 16),
                              Text(
                                message,
                                style: TextStyle(
                                  fontFamily: fontFamily,
                                  fontSize: 13,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ],
                            if (authProvider.successMessage
                                case final message?) ...[
                              const SizedBox(height: 16),
                              Text(
                                message,
                                style: const TextStyle(
                                  fontFamily: fontFamily,
                                  fontSize: 13,
                                  color: burgundy,
                                ),
                              ),
                            ],
                            if (authProvider.pendingVerification
                                case final pending?) ...[
                              const SizedBox(height: 12),
                              Text(
                                'Alamat: ${pending.email}',
                                style: const TextStyle(
                                  fontFamily: fontFamily,
                                  fontSize: 13,
                                  color: mutedText,
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                  key: const ValueKey('resend-verification'),
                                  onPressed: authProvider.isLoading
                                      ? null
                                      : authProvider.resendVerificationEmail,
                                  style: TextButton.styleFrom(
                                    foregroundColor: burgundy,
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: const Text(
                                    'Kirim ulang email verifikasi',
                                    style: TextStyle(
                                      fontFamily: fontFamily,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
