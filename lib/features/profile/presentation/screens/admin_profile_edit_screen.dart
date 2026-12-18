
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/screens/auth_form_validators.dart';
import '../../../auth/models/profile.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/admin_profile_provider.dart';

class AdminProfileEditScreen extends StatefulWidget {
  const AdminProfileEditScreen({
    super.key,
    this.onRequestEmailChange,
  });

  final VoidCallback? onRequestEmailChange;

  @override
  State<AdminProfileEditScreen> createState() =>
      _AdminProfileEditScreenState();
}

class _AdminProfileEditScreenState extends State<AdminProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isInitialized = false;

  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _darkBurgundy = Color(0xFF43091F);
  static const Color _background = Color(0xFFFAF8F9);
  static const Color _textDark = Color(0xFF292329);
  static const Color _textGrey = Color(0xFF89818A);
  static const Color _border = Color(0xFFECE6E9);

  @override
  void initState() {
    super.initState();
    final profile = context.read<AuthProvider>().profile;
    if (profile != null && profile.role == ProfileRole.admin) {
      _fullNameController.text = profile.fullName;
      _phoneController.text = profile.phone ?? '';
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await context.read<AdminProfileProvider>().saveProfile(
      fullName: _fullNameController.text,
      phone: _phoneController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final profileProvider = context.watch<AdminProfileProvider>();
    final profile = authProvider.profile;

    if (authProvider.isLoading && profile == null) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('admin-profile-edit-loading'),
          color: _burgundy,
        ),
      );
    }

    if (profile == null) {
      final message =
          authProvider.errorMessage ??
          'Form profil Admin tidak tersedia untuk sesi ini.';
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      );
    }

    if (profile.role != ProfileRole.admin) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Sesi ini tidak memiliki akses untuk mengedit profil Admin.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (!_isInitialized) {
      _fullNameController.text = profile.fullName;
      _phoneController.text = profile.phone ?? '';
      _isInitialized = true;
    }

    return Container(
      color: _background,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Form(
            key: _formKey,
            child: Column(
              key: const ValueKey('admin-profile-edit-screen'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Edit Profil',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: _darkBurgundy,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Perbarui informasi profil petugas Anda.',
                            style: TextStyle(
                              fontSize: 13,
                              color: _textGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: _burgundy.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.manage_accounts_rounded,
                        color: _burgundy,
                        size: 25,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 26),

                // Profile information
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informasi Pribadi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 20),

                      _buildFieldLabel('Nama Petugas'),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const ValueKey('admin-profile-full-name'),
                        controller: _fullNameController,
                        textCapitalization: TextCapitalization.words,
                        validator: (value) =>
                            AuthFormValidators.requiredText(
                              value,
                              'Nama petugas',
                            ),
                        decoration: _inputDecoration(
                          hint: 'Masukkan nama lengkap',
                          icon: Icons.person_outline_rounded,
                        ),
                      ),

                      const SizedBox(height: 20),

                      _buildFieldLabel('Nomor Telepon'),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const ValueKey('admin-profile-phone'),
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: AuthFormValidators.phone,
                        decoration: _inputDecoration(
                          hint: 'Masukkan nomor telepon',
                          icon: Icons.phone_outlined,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Account information
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informasi Akun',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 18),

                      _buildAccountInfo(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: profile.email,
                      ),
                      const Divider(height: 26, color: _border),
                      _buildAccountInfo(
                        icon: Icons.admin_panel_settings_outlined,
                        label: 'Role',
                        value: 'Admin',
                      ),
                      const Divider(height: 26, color: _border),
                      _buildAccountInfo(
                        icon: Icons.location_on_outlined,
                        label: 'Kode Wilayah Tugas',
                        value: profile.regionId ?? 'Belum tersedia',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Photo information
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _burgundy.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: _burgundy,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Foto profil privat belum dapat diubah sampai '
                          'kontrak akses Storage disepakati.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: _textGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Save button
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    key: const ValueKey('admin-profile-save'),
                    onPressed: profileProvider.isSaving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: _burgundy,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: _burgundy.withValues(
                        alpha: 0.5,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: profileProvider.isSaving
                        ? const SizedBox(
                            width: 21,
                            height: 21,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save_outlined, size: 19),
                              SizedBox(width: 9),
                              Text(
                                'Simpan Perubahan',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                if (profileProvider.errorMessage case final message?) ...[
                  const SizedBox(height: 14),
                  _buildFeedback(
                    message,
                    isError: true,
                    key: const ValueKey('admin-profile-save-error'),
                  ),
                ],

                if (profileProvider.successMessage case final message?) ...[
                  const SizedBox(height: 14),
                  _buildFeedback(
                    message,
                    isError: false,
                    key: const ValueKey('admin-profile-save-success'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: _textDark,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: _textGrey,
        fontSize: 13,
      ),
      prefixIcon: Icon(icon, color: _textGrey, size: 20),
      filled: true,
      fillColor: _background,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: _burgundy,
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  Widget _buildAccountInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _burgundy.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: _burgundy, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: _textGrey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeedback(
    String message, {
    required bool isError,
    required Key key,
  }) {
    final color = isError ? Colors.red.shade700 : Colors.green.shade700;

    return Container(
      key: key,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: color,
            size: 19,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
