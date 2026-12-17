import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_notification.dart';
import '../providers/notification_provider.dart';

class NotificationListScreen extends StatefulWidget {
  const NotificationListScreen({
    super.key,
    required this.title,
    this.autoLoad = true,
  });

  final String title;
  final bool autoLoad;

  @override
  State<NotificationListScreen> createState() => _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.autoLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            context.read<NotificationProvider>().status ==
                NotificationStatus.initial) {
          context.read<NotificationProvider>().loadNotifications();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            key: const ValueKey('notification-refresh'),
            tooltip: 'Muat ulang notifikasi',
            onPressed: provider.isLoading ? null : provider.loadNotifications,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(child: _buildBody(context, provider)),
    );
  }

  Widget _buildBody(BuildContext context, NotificationProvider provider) {
    if (provider.isLoading && provider.notifications.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(key: ValueKey('notification-loading')),
      );
    }

    if (provider.status == NotificationStatus.error &&
        provider.notifications.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            key: const ValueKey('notification-error'),
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage ?? 'Notifikasi gagal dimuat.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey('notification-retry'),
                onPressed: provider.loadNotifications,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.hasEmptyData) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            key: const ValueKey('notification-empty'),
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.notifications_none, size: 48),
              SizedBox(height: 12),
              Text('Belum ada notifikasi.', textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadNotifications,
      child: ListView(
        key: const ValueKey('notification-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (provider.isLoading) const LinearProgressIndicator(),
          if (provider.errorMessage != null)
            _InlineError(
              key: const ValueKey('notification-load-error'),
              message: provider.errorMessage!,
            ),
          if (provider.actionErrorMessage != null)
            _InlineError(
              key: const ValueKey('notification-action-error'),
              message: provider.actionErrorMessage!,
            ),
          for (final notification in provider.notifications)
            _NotificationCard(
              notification: notification,
              isUpdating: provider.markingAsRead.contains(notification.id),
              onMarkAsRead: () => provider.markAsRead(notification.id),
            ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.isUpdating,
    required this.onMarkAsRead,
  });

  final AppNotification notification;
  final bool isUpdating;
  final VoidCallback onMarkAsRead;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      key: ValueKey('notification-${notification.id}'),
      color: notification.isRead ? null : scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    notification.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: notification.isRead
                          ? FontWeight.normal
                          : FontWeight.bold,
                    ),
                  ),
                ),
                if (!notification.isRead)
                  const Icon(
                    Icons.circle,
                    key: ValueKey('notification-unread-indicator'),
                    size: 10,
                    color: Colors.blue,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(notification.message),
            const SizedBox(height: 8),
            Text(
              _formatCreatedAt(notification.createdAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (notification.reportId != null) ...[
              const SizedBox(height: 4),
              Text(
                'Laporan: ${notification.reportId}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (!notification.isRead) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: ValueKey('notification-mark-read-${notification.id}'),
                  onPressed: isUpdating ? null : onMarkAsRead,
                  child: isUpdating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Tandai sudah dibaca'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}

String _formatCreatedAt(DateTime dateTime) {
  final wita = dateTime.toUtc().add(const Duration(hours: 8));
  final day = wita.day.toString().padLeft(2, '0');
  final month = wita.month.toString().padLeft(2, '0');
  final year = wita.year.toString();
  final hour = wita.hour.toString().padLeft(2, '0');
  final minute = wita.minute.toString().padLeft(2, '0');
  return '$day/$month/$year $hour:$minute WITA';
}
