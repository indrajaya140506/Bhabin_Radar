
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/models/profile.dart';
import '../providers/user_profile_provider.dart';
import 'user_change_password_screen.dart';
import 'user_profile_edit_screen.dart';

const Color _burgundy = Color(0xFF650D2D);
const Color _darkBurgundy = Color(0xFF43091F);
const Color _background = Color(0xFFFAF8F9);
const Color _textPrimary = Color(0xFF292329);
const Color _textSecondary = Color(0xFF89828A);
const Color _borderColor = Color(0xFFF0EAED);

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
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Profil',
          style: TextStyle(
            color: _darkBurgundy,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            key: const ValueKey('user-profile-refresh'),
            tooltip: 'Muat ulang profil',
            onPressed: provider.isLoading ? null : provider.loadProfile,
            icon: const Icon(
              Icons.refresh_rounded,
              color: _burgundy,
              size: 22,
            ),
          ),
          const SizedBox(width: 8),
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
        child: CircularProgressIndicator(
          key: ValueKey('user-profile-loading'),
          color: _burgundy,
        ),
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
              _buildStateIcon(Icons.error_outline_rounded),
              const SizedBox(height: 16),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                key: const ValueKey('user-profile-retry'),
                style: FilledButton.styleFrom(
                  backgroundColor: _burgundy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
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
              _buildStateIcon(Icons.person_outline_rounded),
              const SizedBox(height: 16),
              const Text(
                'Data profil belum tersedia.',
                style: TextStyle(
                  color: _textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: provider.loadProfile,
                style: OutlinedButton.styleFrom(
                  foregroundColor: _burgundy,
                  side: const BorderSide(color: _burgundy),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Muat Profil'),
              ),
            ],
          ),
        ),
      );
    }

    final signedPhotoUrl = provider.signedPhotoUrl;

    return RefreshIndicator(
      color: _burgundy,
      onRefresh: provider.loadProfile,
      child: ListView(
        key: const ValueKey('user-profile-content'),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          _buildProfileHeader(profile, signedPhotoUrl),
          if (provider.photoErrorMessage case final photoError?) ...[
            const SizedBox(height: 10),
            Text(
              photoError,
              key: const ValueKey('user-profile-photo-error'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 28),

          const Text(
            'Informasi Pribadi',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _borderColor),
            ),
            child: Column(
              children: [
                _ProfileInfoTile(
                  icon: Icons.person_outline_rounded,
                  label: 'Nama Lengkap',
                  value: profile.fullName,
                ),
                _buildDivider(),
                _ProfileInfoTile(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: profile.email,
                ),
                if (provider.pendingEmailChange case final pendingEmail?) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7E8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Menunggu verifikasi email baru: $pendingEmail',
                      key: const ValueKey('user-profile-pending-email'),
                      style: const TextStyle(
                        color: Color(0xFF9A6A19),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
                _buildDivider(),
                _ProfileInfoTile(
                  icon: Icons.phone_outlined,
                  label: 'Nomor Telepon',
                  value: (profile.phone == null || profile.phone!.isEmpty)
                      ? 'Belum diisi'
                      : profile.phone!,
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          const Text(
            'Pengaturan Akun',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),

          _buildActionTile(
            key: const ValueKey('user-profile-edit-button'),
            icon: Icons.edit_outlined,
            title: 'Edit Profil',
            subtitle: 'Perbarui informasi pribadi',
            onTap: () => _openEditProfile(provider),
          ),
          const SizedBox(height: 10),
          _buildActionTile(
            key: const ValueKey('user-profile-change-password-button'),
            icon: Icons.lock_outline_rounded,
            title: 'Ubah Password',
            subtitle: 'Ganti password akun Anda',
            onTap: () => _openChangePassword(provider),
          ),

          if (widget.onSignOut case final onSignOut?) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              key: const ValueKey('user-profile-logout-button'),
              onPressed: onSignOut,
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Logout'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _burgundy,
                side: const BorderSide(color: _borderColor),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProfileHeader(Profile profile, String? signedPhotoUrl) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        children: [
          CircleAvatar(
            key: const ValueKey('user-profile-avatar'),
            radius: 42,
            backgroundColor: const Color(0xFFF4E9ED),
            backgroundImage: signedPhotoUrl != null
                ? NetworkImage(signedPhotoUrl)
                : null,
            child: signedPhotoUrl == null
                ? const Icon(
                    Icons.person_rounded,
                    size: 42,
                    color: _burgundy,
                  )
                : null,
          ),
          const SizedBox(height: 14),
          Text(
            profile.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            profile.email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF7EEF1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Akun User',
              style: TextStyle(
                color: _burgundy,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required Key key,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        key: key,
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 15,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: _borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7EEF1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: _burgundy, size: 20),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: _textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: _textSecondary,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStateIcon(IconData icon) {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: const Color(0xFFF4E9ED),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Icon(icon, color: _burgundy, size: 34),
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Divider(height: 1, color: _borderColor),
    );
  }
}

class _ProfileInfoTile extends StatelessWidget {
  const _ProfileInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFF7EEF1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: _burgundy,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: _textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
