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
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  Uint8List? _selectedPhotoBytes;
  String? _selectedPhotoExt;

  @override
  void initState() {
    super.initState();
    final profile = context.read<UserProfileProvider>().profile;
    _nameController = TextEditingController(text: profile?.fullName ?? '');
    _emailController = TextEditingController(text: profile?.email ?? '');
    _phoneController = TextEditingController(text: profile?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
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
      newEmail: _emailController.text,
      photoBytes: _selectedPhotoBytes,
      photoExtension: _selectedPhotoExt,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProfileProvider>();
    final profile = provider.profile;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil User')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  key: const ValueKey('user-profile-edit-screen'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (profile?.photoUrl != null ||
                        _selectedPhotoBytes != null ||
                        widget.onPickPhoto != null) ...[
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundImage: _selectedPhotoBytes != null
                                ? MemoryImage(_selectedPhotoBytes!)
                                : (provider.signedPhotoUrl != null
                                      ? NetworkImage(provider.signedPhotoUrl!)
                                            as ImageProvider
                                      : null),
                            child:
                                _selectedPhotoBytes == null &&
                                    provider.signedPhotoUrl == null
                                ? const Icon(Icons.person)
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _selectedPhotoBytes != null
                                  ? 'Foto baru siap disimpan (JPG/PNG maks 5 MB).'
                                  : 'Foto profil disimpan secara privat.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          if (widget.onPickPhoto != null)
                            OutlinedButton(
                              key: const ValueKey('user-profile-pick-photo'),
                              onPressed: provider.isSaving ? null : _pickPhoto,
                              child: const Text('Pilih Foto'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      key: const ValueKey('edit-profile-full-name'),
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama lengkap',
                      ),
                      validator: ProfileFormValidators.fullName,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('edit-profile-email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        helperText:
                            'Perubahan email memerlukan verifikasi. Email lama tetap aktif sampai dikonfirmasi.',
                        helperMaxLines: 2,
                      ),
                      validator: ProfileFormValidators.email,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('edit-profile-phone'),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor telepon',
                      ),
                      validator: ProfileFormValidators.phone,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      key: const ValueKey('edit-profile-submit'),
                      onPressed: provider.isSaving ? null : _submit,
                      child: provider.isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Simpan Perubahan'),
                    ),
                    if (provider.errorMessage case final message?) ...[
                      const SizedBox(height: 16),
                      Text(
                        message,
                        key: const ValueKey('edit-profile-error'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    if (provider.successMessage case final message?) ...[
                      const SizedBox(height: 16),
                      Text(
                        message,
                        key: const ValueKey('edit-profile-success'),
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
