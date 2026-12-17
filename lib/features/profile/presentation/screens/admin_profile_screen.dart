import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/models/profile.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({
    super.key,
    this.onEditProfile,
    this.onChangePassword,
    this.onSignOut,
  });

  final VoidCallback? onEditProfile;
  final VoidCallback? onChangePassword;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    if (authProvider.isLoading && authProvider.profile == null) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('admin-profile-loading'),
        ),
      );
    }

    final profile = authProvider.profile;
    if (profile == null) {
      return _ProfileUnavailable(
        message:
            authProvider.errorMessage ??
            'Profil Admin tidak tersedia untuk sesi ini.',
      );
    }
    if (profile.role != ProfileRole.admin) {
      return const _ProfileUnavailable(
        message: 'Sesi ini tidak memiliki akses ke profil Admin.',
      );
    }

    return ListView(
      key: const ValueKey('admin-profile-screen'),
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 40,
                child: Icon(Icons.person_outline, size: 40),
              ),
              const SizedBox(height: 8),
              Text(
                profile.photoUrl?.trim().isNotEmpty == true
                    ? 'Foto profil privat menunggu integrasi Storage.'
                    : 'Foto profil belum ditambahkan.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _ProfileField(label: 'Nama petugas', value: profile.fullName),
        _ProfileField(label: 'Email', value: profile.email),
        _ProfileField(
          label: 'Nomor telepon',
          value: profile.phone ?? 'Belum tersedia',
        ),
        _ProfileField(
          label: 'Kode wilayah tugas',
          value: profile.regionId ?? 'Belum tersedia',
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const ValueKey('admin-profile-edit'),
          onPressed: onEditProfile,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit Profil'),
        ),
        if (onEditProfile == null)
          const _IntegrationNote(
            message:
                'Edit profil menunggu integrasi route T02 dan repository T13.',
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('admin-profile-change-password'),
          onPressed: onChangePassword,
          icon: const Icon(Icons.lock_outline),
          label: const Text('Ubah Password'),
        ),
        if (onChangePassword == null)
          const _IntegrationNote(
            message: 'Navigasi ubah password menunggu integrasi route T02.',
          ),
        if (onSignOut case final callback?) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            key: const ValueKey('admin-profile-logout-button'),
            onPressed: callback,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
        if (authProvider.pendingEmailChange case final email?) ...[
          const SizedBox(height: 16),
          Text(
            'Perubahan email ke $email menunggu verifikasi. '
            'Email saat ini tetap aktif sampai terkonfirmasi.',
          ),
        ],
      ],
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(value),
    );
  }
}

class _IntegrationNote extends StatelessWidget {
  const _IntegrationNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(message, textAlign: TextAlign.center),
    );
  }
}

class _ProfileUnavailable extends StatelessWidget {
  const _ProfileUnavailable({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}
