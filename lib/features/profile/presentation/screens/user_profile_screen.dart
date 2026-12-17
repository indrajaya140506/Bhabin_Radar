import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/models/profile.dart';
import '../providers/user_profile_provider.dart';
import 'user_change_password_screen.dart';
import 'user_profile_edit_screen.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({
    super.key,
    this.onEditProfile,
    this.onChangePassword,
    this.onSignOut,
    this.autoLoad = true,
  });

  final VoidCallback? onEditProfile;
  final VoidCallback? onChangePassword;
  final VoidCallback? onSignOut;
  final bool autoLoad;

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.autoLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        final provider = context.read<UserProfileProvider>();
        if (provider.profile == null && !provider.isLoading) {
          provider.loadProfile();
        }
      });
    }
  }

  void _openEditProfile(UserProfileProvider provider) {
    if (widget.onEditProfile case final callback?) {
      callback();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider<UserProfileProvider>.value(
          value: provider,
          child: const UserProfileEditScreen(),
        ),
      ),
    );
  }

  void _openChangePassword(UserProfileProvider provider) {
    if (widget.onChangePassword case final callback?) {
      callback();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider<UserProfileProvider>.value(
          value: provider,
          child: const UserChangePasswordScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProfileProvider>();
    final profile = provider.profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil User'),
        actions: [
          IconButton(
            key: const ValueKey('user-profile-refresh'),
            tooltip: 'Muat ulang profil',
            onPressed: provider.isLoading ? null : provider.loadProfile,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(child: _buildBody(context, provider, profile)),
    );
  }

  Widget _buildBody(
    BuildContext context,
    UserProfileProvider provider,
    Profile? profile,
  ) {
    if (provider.isLoading && profile == null) {
      return const Center(
        child: CircularProgressIndicator(key: ValueKey('user-profile-loading')),
      );
    }

    if (profile == null && provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            key: const ValueKey('user-profile-error'),
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey('user-profile-retry'),
                onPressed: provider.loadProfile,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (profile == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            key: const ValueKey('user-profile-empty'),
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.person_outline, size: 48),
              const SizedBox(height: 12),
              const Text('Data profil belum tersedia.'),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: provider.loadProfile,
                child: const Text('Muat Profil'),
              ),
            ],
          ),
        ),
      );
    }

    final signedPhotoUrl = provider.signedPhotoUrl;
    return RefreshIndicator(
      onRefresh: provider.loadProfile,
      child: ListView(
        key: const ValueKey('user-profile-content'),
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              key: const ValueKey('user-profile-avatar'),
              radius: 44,
              backgroundImage: signedPhotoUrl != null
                  ? NetworkImage(signedPhotoUrl)
                  : null,
              child: signedPhotoUrl == null
                  ? const Icon(Icons.person, size: 44)
                  : null,
            ),
          ),
          if (provider.photoErrorMessage case final photoError?) ...[
            const SizedBox(height: 8),
            Text(
              photoError,
              key: const ValueKey('user-profile-photo-error'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProfileInfoTile(
                    label: 'Nama Lengkap',
                    value: profile.fullName,
                  ),
                  const Divider(height: 24),
                  _ProfileInfoTile(label: 'Email', value: profile.email),
                  if (provider.pendingEmailChange case final pendingEmail?) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Menunggu verifikasi email baru: $pendingEmail',
                      key: const ValueKey('user-profile-pending-email'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const Divider(height: 24),
                  _ProfileInfoTile(
                    label: 'Nomor Telepon',
                    value: (profile.phone == null || profile.phone!.isEmpty)
                        ? 'Belum diisi'
                        : profile.phone!,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const ValueKey('user-profile-edit-button'),
            onPressed: () => _openEditProfile(provider),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Profil'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const ValueKey('user-profile-change-password-button'),
            onPressed: () => _openChangePassword(provider),
            icon: const Icon(Icons.lock_outline),
            label: const Text('Ubah Password'),
          ),
          if (widget.onSignOut case final onSignOut?) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              key: const ValueKey('user-profile-logout-button'),
              onPressed: onSignOut,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileInfoTile extends StatelessWidget {
  const _ProfileInfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}
