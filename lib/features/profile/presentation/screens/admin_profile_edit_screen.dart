import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/screens/auth_form_validators.dart';
import '../../../auth/models/profile.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

typedef AdminProfileSaveCallback =
    Future<void> Function({required String fullName, required String phone});

class AdminProfileSaveFailure implements Exception {
  const AdminProfileSaveFailure(this.message);

  final String message;
}

class AdminProfileEditScreen extends StatefulWidget {
  const AdminProfileEditScreen({
    super.key,
    this.onSave,
    this.onRequestEmailChange,
  });

  final AdminProfileSaveCallback? onSave;
  final VoidCallback? onRequestEmailChange;

  @override
  State<AdminProfileEditScreen> createState() => _AdminProfileEditScreenState();
}

class _AdminProfileEditScreenState extends State<AdminProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isInitialized = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _successMessage;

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
    if (!_formKey.currentState!.validate() || widget.onSave == null) {
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _successMessage = null;
    });

    try {
      await widget.onSave!(
        fullName: _fullNameController.text.trim(),
        phone: _phoneController.text.trim(),
      );
      if (mounted) {
        setState(() {
          _successMessage = 'Profil berhasil disimpan.';
        });
      }
    } on AdminProfileSaveFailure catch (failure) {
      if (mounted) {
        setState(() {
          _errorMessage = failure.message;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final profile = authProvider.profile;
    if (authProvider.isLoading && profile == null) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('admin-profile-edit-loading'),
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

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            key: const ValueKey('admin-profile-edit-screen'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const ValueKey('admin-profile-full-name'),
                controller: _fullNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama petugas'),
                validator: (value) =>
                    AuthFormValidators.requiredText(value, 'Nama petugas'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('admin-profile-phone'),
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Nomor telepon'),
                validator: (value) =>
                    AuthFormValidators.requiredText(value, 'Nomor telepon'),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Email'),
                subtitle: Text(profile.email),
                trailing: IconButton(
                  key: const ValueKey('admin-profile-request-email-change'),
                  tooltip: 'Ajukan perubahan email',
                  onPressed: widget.onRequestEmailChange,
                  icon: const Icon(Icons.edit_outlined),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Role'),
                subtitle: const Text('Admin'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Kode wilayah tugas'),
                subtitle: Text(profile.regionId ?? 'Belum tersedia'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Foto profil privat belum dapat diubah sampai kontrak akses '
                'Storage disepakati.',
              ),
              if (widget.onSave == null) ...[
                const SizedBox(height: 12),
                const Text(
                  'Penyimpanan profil menunggu integrasi repository bersama T13.',
                  key: ValueKey('admin-profile-save-blocked'),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                key: const ValueKey('admin-profile-save'),
                onPressed: widget.onSave == null || _isSaving ? null : _save,
                child: _isSaving
                    ? const CircularProgressIndicator()
                    : const Text('Simpan Profil'),
              ),
              if (_errorMessage case final message?) ...[
                const SizedBox(height: 12),
                Text(
                  message,
                  key: const ValueKey('admin-profile-save-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (_successMessage case final message?) ...[
                const SizedBox(height: 12),
                Text(
                  message,
                  key: const ValueKey('admin-profile-save-success'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
