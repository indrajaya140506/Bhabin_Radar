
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
  State<NotificationListScreen> createState() =>
      _NotificationListScreenState();
}

class _NotificationListScreenState extends State<NotificationListScreen> {
  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _background = Color(0xFFFAF8F9);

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
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: _burgundy,
          ),
        ),
        actions: [
          IconButton(
            key: const ValueKey('notification-refresh'),
            tooltip: 'Muat ulang notifikasi',
            onPressed: provider.isLoading
                ? null
                : provider.loadNotifications,
            icon: const Icon(
              Icons.refresh_rounded,
              color: _burgundy,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: _buildBody(context, provider),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    NotificationProvider provider,
  ) {
    if (provider.isLoading && provider.notifications.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('notification-loading'),
          color: _burgundy,
          strokeWidth: 2.5,
        ),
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
              const _NotificationStateIcon(
                icon: Icons.error_outline_rounded,
              ),
              const SizedBox(height: 16),
              const Text(
                'Gagal Memuat Notifikasi',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF292529),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                provider.errorMessage ?? 'Notifikasi gagal dimuat.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                key: const ValueKey('notification-retry'),
                onPressed: provider.loadNotifications,
                style: _buttonStyle(),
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
              _NotificationStateIcon(
                icon: Icons.notifications_none_rounded,
              ),
              SizedBox(height: 16),
              Text(
                'Belum Ada Notifikasi',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF292529),
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Notifikasi terbaru akan muncul di halaman ini.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: Color(0xFF898389),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: _burgundy,
      onRefresh: provider.loadNotifications,
      child: ListView(
        key: const ValueKey('notification-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          const Text(
            'Pemberitahuan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xFF292529),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Informasi terbaru mengenai aktivitas laporan Anda.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF898389),
            ),
          ),
          const SizedBox(height: 18),

          if (provider.isLoading)
            const LinearProgressIndicator(
              color: _burgundy,
              backgroundColor: Color(0xFFEDE7EA),
            ),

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
              isUpdating:
                  provider.markingAsRead.contains(notification.id),
              onMarkAsRead: () =>
                  provider.markAsRead(notification.id),
            ),
        ],
      ),
    );
  }

  ButtonStyle _buttonStyle() {
    return FilledButton.styleFrom(
      backgroundColor: _burgundy,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 13,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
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

  static const Color _burgundy = Color(0xFF650D2D);

  @override
  Widget build(BuildContext context) {
    final isRead = notification.isRead;

    return Container(
      key: ValueKey('notification-${notification.id}'),
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isRead
              ? const Color(0xFFEFECEF)
              : _burgundy.withOpacity(0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _burgundy.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: _burgundy,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isRead
                              ? FontWeight.w500
                              : FontWeight.w700,
                          color: const Color(0xFF292529),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _formatCreatedAt(notification.createdAt),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF898389),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isRead)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 5),
                    decoration: const BoxDecoration(
                      color: _burgundy,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 13),

            Text(
              notification.message,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF625D64),
                height: 1.6,
              ),
            ),

            if (notification.reportId != null) ...[
              const SizedBox(height: 11),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF8F9),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      size: 15,
                      color: _burgundy,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Laporan: ${notification.reportId}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF625D64),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (!isRead) ...[
              const SizedBox(height: 12),
              const Divider(
                height: 1,
                color: Color(0xFFF0EDEF),
              ),
              const SizedBox(height: 5),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: ValueKey(
                    'notification-mark-read-${notification.id}',
                  ),
                  onPressed: isUpdating ? null : onMarkAsRead,
                  style: TextButton.styleFrom(
                    foregroundColor: _burgundy,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                  ),
                  child: isUpdating
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            color: _burgundy,
                            strokeWidth: 2,
                          ),
                        )
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.done_all_rounded,
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Tandai sudah dibaca',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 10),
              const Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 14,
                    color: Color(0xFF8A858B),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Sudah dibaca',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF8A858B),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: Theme.of(context).colorScheme.error,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _NotificationStateIcon extends StatelessWidget {
  const _NotificationStateIcon({
    required this.icon,
  });

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: const Color(0xFF650D2D).withOpacity(0.07),
        borderRadius: BorderRadius.circular(19),
      ),
      child: Icon(
        icon,
        size: 30,
        color: const Color(0xFF650D2D),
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
