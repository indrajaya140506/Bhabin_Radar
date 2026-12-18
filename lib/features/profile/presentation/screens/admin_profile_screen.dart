import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../app/routing/app_routes.dart';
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

  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _darkBurgundy = Color(0xFF43091F);
  static const Color _background = Color(0xFFFAF8F9);
  static const Color _textDark = Color(0xFF292329);
  static const Color _textGrey = Color(0xFF817980);
  static const Color _border = Color(0xFFECE6E9);

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    if (authProvider.isLoading && authProvider.profile == null) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('admin-profile-loading'),
          color: _burgundy,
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

    return Container(
      color: _background,
      child: ListView(
        key: const ValueKey('admin-profile-screen'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          24 + MediaQuery.paddingOf(context).bottom + 96,
        ),
        children: [
          // Header
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Profil',
                  style: TextStyle(
                    color: _darkBurgundy,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _burgundy.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: _burgundy,
                  size: 25,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Profile Card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_burgundy, _darkBurgundy],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.35),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 43,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  profile.fullName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  profile.email,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'ADMIN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Personal Information
          const Text(
            'Informasi Profil',
            style: TextStyle(
              color: _textDark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _border),
            ),
            child: Column(
              children: [
                _ProfileField(
                  icon: Icons.person_outline_rounded,
                  label: 'Nama Petugas',
                  value: profile.fullName,
                ),
                _buildDivider(),
                _ProfileField(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: profile.email,
                ),
                _buildDivider(),
                _ProfileField(
                  icon: Icons.phone_outlined,
                  label: 'Nomor Telepon',
                  value: profile.phone ?? 'Belum tersedia',
                ),
                _buildDivider(),
                _ProfileField(
                  icon: Icons.location_on_outlined,
                  label: 'Kode Wilayah Tugas',
                  value: profile.regionId ?? 'Belum tersedia',
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Center(
            child: Text(
              profile.photoUrl?.trim().isNotEmpty == true
                  ? 'Foto profil privat menunggu integrasi Storage.'
                  : 'Foto profil belum ditambahkan.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _textGrey,
                fontSize: 11,
              ),
            ),
          ),

          const SizedBox(height: 28),

          // Account Settings
          const Text(
            'Pengaturan Akun',
            style: TextStyle(
              color: _textDark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          _ProfileAction(
            icon: Icons.edit_outlined,
            title: 'Edit Profil',
            subtitle: 'Perbarui informasi profil Anda',
            onTap: onEditProfile,
          ),

          if (onEditProfile == null)
            const _IntegrationNote(
              message:
                  'Edit profil menunggu integrasi route T02 dan repository T13.',
            ),

          const SizedBox(height: 10),

          _ProfileAction(
            icon: Icons.lock_outline_rounded,
            title: 'Ubah Password',
            subtitle: 'Perbarui kata sandi akun Anda',
            onTap: onChangePassword,
          ),

          if (onChangePassword == null)
            const _IntegrationNote(
              message: 'Navigasi ubah password menunggu integrasi route T02.',
            ),

          if (authProvider.pendingEmailChange case final email?) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E8),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF3E2B8)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFF9A6B16),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Perubahan email ke $email menunggu verifikasi. '
                      'Email saat ini tetap aktif sampai terkonfirmasi.',
                      style: const TextStyle(
                        color: Color(0xFF76551C),
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 28),

          // Logout
          OutlinedButton.icon(
            key: const ValueKey('admin-profile-logout-button'),
            onPressed: authProvider.isLoading
                ? null
                : () => _confirmAndSignOut(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: _burgundy,
              side: const BorderSide(
                color: _burgundy,
                width: 1.2,
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.logout_rounded, size: 20),
            label: const Text(
              'Logout',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: _border,
    );
  }

  Future<void> _confirmAndSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Konfirmasi Logout',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _textDark,
          ),
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun Admin?',
          style: TextStyle(
            color: _textGrey,
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Batal',
              style: TextStyle(color: _textGrey),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: _burgundy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    if (onSignOut case final callback?) {
      callback();
      return;
    }

    final authProvider = context.read<AuthProvider>();
    await authProvider.signOut();

    if (context.mounted && authProvider.errorMessage == null) {
      context.go(AppRoutes.login);
    }
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _textDark = Color(0xFF292329);
  static const Color _textGrey = Color(0xFF817980);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _burgundy.withOpacity(0.07),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: _burgundy,
              size: 19,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: _textGrey,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: _textDark,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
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

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _textDark = Color(0xFF292329);
  static const Color _textGrey = Color(0xFF817980);
  static const Color _border = Color(0xFFECE6E9);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: _border),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _burgundy.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: _burgundy,
                  size: 21,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: _textGrey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: _textGrey,
                size: 22,
              ),
            ],
          ),
        ),
      ),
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
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF817980),
          fontSize: 11,
          height: 1.4,
        ),
      ),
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
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF817980),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}