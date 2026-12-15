import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../routing/app_routes.dart';

class NavigationPlaceholderScreen extends StatelessWidget {
  const NavigationPlaceholderScreen({
    super.key,
    required this.title,
    this.showAccountActions = false,
  });

  final String title;
  final bool showAccountActions;

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              key: ValueKey('page-title-$title'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              showAccountActions
                  ? 'Kelola kredensial akun atau keluar dari sesi.'
                  : 'Halaman ini akan diimplementasikan pada task fitur terkait.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (showAccountActions) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => context.go(AppRoutes.changeEmail),
                child: const Text('Ubah Email'),
              ),
              OutlinedButton(
                onPressed: () => context.go(AppRoutes.changePassword),
                child: const Text('Ubah Password'),
              ),
              FilledButton(
                key: const ValueKey('logout-button'),
                onPressed: authProvider.isLoading ? null : authProvider.signOut,
                child: const Text('Logout'),
              ),
              if (authProvider.errorMessage case final message?) ...[
                const SizedBox(height: 12),
                Text(
                  message,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
