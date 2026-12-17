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
  State<AdminProfileEditScreen> createState() => _AdminProfileEditScreenState();
}

class _AdminProfileEditScreenState extends State<AdminProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isInitialized = false;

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
                validator: AuthFormValidators.phone,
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
              const SizedBox(height: 20),
              FilledButton(
                key: const ValueKey('admin-profile-save'),
                onPressed: profileProvider.isSaving ? null : _save,
                child: profileProvider.isSaving
                    ? const CircularProgressIndicator()
                    : const Text('Simpan Profil'),
              ),
              if (profileProvider.errorMessage case final message?) ...[
                const SizedBox(height: 12),
                Text(
                  message,
                  key: const ValueKey('admin-profile-save-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (profileProvider.successMessage case final message?) ...[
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
