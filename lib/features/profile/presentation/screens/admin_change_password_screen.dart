
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/screens/change_password_screen.dart';
import '../../../auth/models/profile.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class AdminChangePasswordScreen extends StatelessWidget {
  const AdminChangePasswordScreen({super.key});

  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _darkBurgundy = Color(0xFF43091F);
  static const Color _lightBurgundy = Color(0xFF8A3150);
  static const Color _background = Color(0xFFFAF8F9);
  static const Color _textDark = Color(0xFF292329);
  static const Color _textGrey = Color(0xFF817981);

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    if (authProvider.isLoading && authProvider.profile == null) {
      return const Scaffold(
        backgroundColor: _background,
        body: Center(
          child: CircularProgressIndicator(
            color: _burgundy,
            strokeWidth: 2.5,
          ),
        ),
      );
    }

    final profile = authProvider.profile;

    if (profile == null) {
      final message = authProvider.errorMessage ??
          'Ubah password Admin tidak tersedia untuk sesi ini.';

      return _buildMessage(
        icon: Icons.lock_outline_rounded,
        title: 'Sesi Tidak Tersedia',
        message: message,
      );
    }

    if (profile.role != ProfileRole.admin) {
      return _buildMessage(
        icon: Icons.admin_panel_settings_outlined,
        title: 'Akses Ditolak',
        message:
            'Sesi ini tidak memiliki akses untuk mengubah password Admin.',
      );
    }

    return const ChangePasswordScreen();
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 26,
                vertical: 32,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: _burgundy.withValues(alpha: 0.10),
                ),
                boxShadow: [
                  BoxShadow(
                    color: _darkBurgundy.withValues(alpha: 0.06),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          _burgundy,
                          _darkBurgundy,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: _burgundy.withValues(alpha: 0.20),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _darkBurgundy,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _textGrey,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: 42,
                    height: 3,
                    decoration: BoxDecoration(
                      color: _lightBurgundy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
