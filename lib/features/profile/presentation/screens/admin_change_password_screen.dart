import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/screens/change_password_screen.dart';
import '../../../auth/models/profile.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class AdminChangePasswordScreen extends StatelessWidget {
  const AdminChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    if (authProvider.isLoading && authProvider.profile == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final profile = authProvider.profile;
    if (profile == null) {
      final message =
          authProvider.errorMessage ??
          'Ubah password Admin tidak tersedia untuk sesi ini.';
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
            'Sesi ini tidak memiliki akses untuk mengubah password Admin.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return const ChangePasswordScreen();
  }
}
