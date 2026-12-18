
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/user_profile_provider.dart';

typedef ProfilePhotoPicker =
    Future<({Uint8List bytes, String extension})?> Function();

class UserProfileEditScreen extends StatefulWidget {
  const UserProfileEditScreen({super.key, this.onPickPhoto});

  final ProfilePhotoPicker? onPickPhoto;

  @override
  State<UserProfileEditScreen> createState() => _UserProfileEditScreenState();
}

class _UserProfileEditScreenState extends State<UserProfileEditScreen> {
  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _darkBurgundy = Color(0xFF43091F);
  static const Color _background = Color(0xFFFAF8F9);
  static const Color _textDark = Color(0xFF292329);
  static const Color _textGrey = Color(0xFF817980);
  static const Color _border = Color(0xFFECE6E9);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  Uint8List? _selectedPhotoBytes;
  String? _selectedPhotoExt;

  @override
  void initState() {
    super.initState();
    final profile = context.read<UserProfileProvider>().profile;
    _nameController = TextEditingController(text: profile?.fullName ?? '');
    _phoneController = TextEditingController(text: profile?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = widget.onPickPhoto;
    if (picker == null) {
      return;
    }
    final picked = await picker();
    if (!mounted || picked == null) {
      return;
    }
    setState(() {
      _selectedPhotoBytes = picked.bytes;
      _selectedPhotoExt = picked.extension;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await context.read<UserProfileProvider>().saveProfile(
      fullName: _nameController.text,
      phone: _phoneController.text,
      photoBytes: _selectedPhotoBytes,
      photoExtension: _selectedPhotoExt,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProfileProvider>();
    final profile = provider.profile;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: _textDark,
            size: 20,
          ),
        ),
        title: const Text(
          'Edit Profil',
          style: TextStyle(
            color: _textDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  key: const ValueKey('user-profile-edit-screen'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    const Text(
                      'Informasi Profil',
                      style: TextStyle(
                        color: _darkBurgundy,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Perbarui informasi pribadi akun Anda.',
                      style: TextStyle(
                        color: _textGrey,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Profile Photo
                    if (profile?.photoUrl != null ||
                        _selectedPhotoBytes != null ||
                        widget.onPickPhoto != null) ...[
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: _border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _burgundy.withOpacity(0.2),
                                  width: 2,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 32,
                                backgroundColor: _burgundy.withOpacity(0.08),
                                backgroundImage: _selectedPhotoBytes != null
                                    ? MemoryImage(_selectedPhotoBytes!)
                                    : (provider.signedPhotoUrl != null
                                          ? NetworkImage(
                                                  provider.signedPhotoUrl!,
                                                )
                                                as ImageProvider
                                          : null),
                                child:
                                    _selectedPhotoBytes == null &&
                                        provider.signedPhotoUrl == null
                                    ? const Icon(
                                        Icons.person_outline_rounded,
                                        color: _burgundy,
                                        size: 32,
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Foto Profil',
                                    style: TextStyle(
                                      color: _textDark,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    _selectedPhotoBytes != null
                                        ? 'Foto baru siap disimpan.'
                                        : 'Foto profil disimpan secara privat.',
                                    style: const TextStyle(
                                      color: _textGrey,
                                      fontSize: 11,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'JPG/PNG maksimal 5 MB',
                                    style: TextStyle(
                                      color: _textGrey,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (widget.onPickPhoto != null)
                              OutlinedButton(
                                key: const ValueKey('user-profile-pick-photo'),
                                onPressed: provider.isSaving ? null : _pickPhoto,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: _burgundy,
                                  side: const BorderSide(color: _burgundy),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                ),
                                child: const Text(
                                  'Pilih',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                    ],

                    // Personal Information
                    const Text(
                      'Data Pribadi',
                      style: TextStyle(
                        color: _textDark,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Full Name
                    _buildFieldLabel('Nama Lengkap'),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const ValueKey('edit-profile-full-name'),
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(
                        color: _textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: _inputDecoration(
                        hint: 'Masukkan nama lengkap',
                        icon: Icons.person_outline_rounded,
                      ),
                      validator: ProfileFormValidators.fullName,
                    ),

                    const SizedBox(height: 20),

                    // Email - Read Only
                    _buildFieldLabel('Email'),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const ValueKey('edit-profile-email'),
                      initialValue: profile?.email ?? '',
                      readOnly: true,
                      enabled: false,
                      style: const TextStyle(
                        color: _textGrey,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: _inputDecoration(
                        hint: 'Email akun',
                        icon: Icons.email_outlined,
                        disabled: true,
                      ).copyWith(
                        helperText:
                            'Email bersifat permanen dan tidak dapat diubah.',
                        helperStyle: const TextStyle(
                          color: _textGrey,
                          fontSize: 11,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Phone Number
                    _buildFieldLabel('Nomor Telepon'),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const ValueKey('edit-profile-phone'),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(
                        color: _textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: _inputDecoration(
                        hint: 'Masukkan nomor telepon',
                        icon: Icons.phone_outlined,
                      ),
                      validator: ProfileFormValidators.phone,
                    ),

                    const SizedBox(height: 28),

                    // Save Button
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        key: const ValueKey('edit-profile-submit'),
                        onPressed: provider.isSaving ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: _burgundy,
                          disabledBackgroundColor: _burgundy.withOpacity(0.5),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: provider.isSaving
                            ? const SizedBox(
                                height: 21,
                                width: 21,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.save_outlined, size: 20),
                                  SizedBox(width: 9),
                                  Text(
                                    'Simpan Perubahan',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    // Error Message
                    if (provider.errorMessage case final message?) ...[
                      const SizedBox(height: 16),
                      _buildMessage(
                        message,
                        isSuccess: false,
                        key: const ValueKey('edit-profile-error'),
                      ),
                    ],

                    // Success Message
                    if (provider.successMessage case final message?) ...[
                      const SizedBox(height: 16),
                      _buildMessage(
                        message,
                        isSuccess: true,
                        key: const ValueKey('edit-profile-success'),
                      ),
                    ],

                    const SizedBox(height: 16),
                    const Center(
                      child: Text(
                        'Pastikan informasi profil Anda sudah benar.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _textGrey,
                          fontSize: 11,
                        ),
                      ),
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

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: _textDark,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    bool disabled = false,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFB0A8AD),
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: disabled ? _textGrey : _burgundy,
        size: 21,
      ),
      filled: true,
      fillColor: disabled ? const Color(0xFFF2EFF1) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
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
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _border),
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

  Widget _buildMessage(
    String message, {
    required bool isSuccess,
    required Key key,
  }) {
    final color = isSuccess
        ? const Color(0xFF237A50)
        : const Color(0xFFB3261E);

    return Container(
      key: key,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isSuccess
            ? const Color(0xFFEAF6EF)
            : const Color(0xFFFFF1F1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSuccess
              ? const Color(0xFFCBE8D5)
              : const Color(0xFFFFD6D6),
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
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
