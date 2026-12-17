import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/models/profile.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../models/dashboard_summary.dart';
import '../providers/admin_dashboard_provider.dart';
import '../widgets/dashboard_shared_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({
    super.key,
    this.profile,
    this.autoLoad = true,
    this.onOpenReportsPressed,
    this.onOpenNotificationsPressed,
    this.onOpenReportPressed,
  });

  final Profile? profile;
  final bool autoLoad;
  final VoidCallback? onOpenReportsPressed;
  final VoidCallback? onOpenNotificationsPressed;
  final ValueChanged<DashboardReportItem>? onOpenReportPressed;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  AdminDashboardProvider? _loadRequestedBy;
  String? _loadRequestedForAdmin;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.autoLoad) {
      return;
    }
    final profile = _resolveProfile(context, listen: true);
    if (profile == null) {
      return;
    }
    final provider = context.read<AdminDashboardProvider>();
    if (identical(provider, _loadRequestedBy) &&
        profile.id == _loadRequestedForAdmin) {
      return;
    }

    _loadRequestedBy = provider;
    _loadRequestedForAdmin = profile.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          identical(context.read<AdminDashboardProvider>(), provider)) {
        provider.load(profile);
      }
    });
  }

  Profile? _resolveProfile(BuildContext context, {bool listen = false}) {
    if (widget.profile != null) {
      return widget.profile;
    }
    try {
      return Provider.of<AuthProvider>(context, listen: listen).profile;
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _reload(BuildContext context) async {
    final profile = _resolveProfile(context);
    if (profile != null) {
      await context.read<AdminDashboardProvider>().load(profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminDashboardProvider>();
    final profile = _resolveProfile(context);

    if (provider.isLoading ||
        (_loadRequestedBy != null &&
            provider.summary == null &&
            provider.errorMessage == null)) {
      return const DashboardLoadingView(
        indicatorKey: ValueKey('admin-dashboard-loading'),
      );
    }

    if (provider.errorMessage case final error?) {
      return DashboardErrorView(
        containerKey: const ValueKey('admin-dashboard-error'),
        retryButtonKey: const ValueKey('admin-dashboard-retry'),
        message: error,
        onRetry: profile == null ? null : () => _reload(context),
      );
    }

    final summary = provider.summary;
    if (summary == null) {
      return DashboardErrorView(
        containerKey: const ValueKey('admin-dashboard-uninitialized'),
        retryButtonKey: const ValueKey('admin-dashboard-retry'),
        message: 'Data dashboard Admin belum dimuat.',
        onRetry: profile == null ? null : () => _reload(context),
      );
    }

    final theme = Theme.of(context);
    final regionLabel = summary.regionName ?? summary.regionId;

    return SafeArea(
      key: const ValueKey('admin-dashboard-screen'),
      child: RefreshIndicator(
        onRefresh: () => _reload(context),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dashboard Petugas',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Wilayah Tugas: $regionLabel',
                      key: const ValueKey('admin-dashboard-region'),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ringkasan Laporan Wilayah',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 560 ? 4 : 2;
                final spacing = 10.0;
                final itemWidth =
                    (constraints.maxWidth - (spacing * (columns - 1))) /
                    columns;
                final metrics = [
                  (
                    label: 'Total Laporan',
                    count: summary.totalReports,
                    key: const ValueKey('admin-metric-total'),
                    color: theme.colorScheme.primary,
                  ),
                  (
                    label: 'Laporan Baru',
                    count: summary.newReportsCount,
                    key: const ValueKey('admin-metric-new'),
                    color: theme.colorScheme.secondary,
                  ),
                  (
                    label: 'Diproses',
                    count: summary.inProgressCount,
                    key: const ValueKey('admin-metric-in-progress'),
                    color: theme.colorScheme.tertiary,
                  ),
                  (
                    label: 'Selesai',
                    count: summary.completedCount,
                    key: const ValueKey('admin-metric-completed'),
                    color: theme.colorScheme.primary,
                  ),
                ];

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final metric in metrics)
                      SizedBox(
                        width: itemWidth,
                        child: DashboardMetricCard(
                          label: metric.label,
                          count: metric.count,
                          valueKey: metric.key,
                          accentColor: metric.color,
                        ),
                      ),
                  ],
                );
              },
            ),
            if (summary.rejectedCount > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Laporan ditolak: ${summary.rejectedCount}',
                key: const ValueKey('admin-metric-rejected-note'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Card(
              key: const ValueKey('admin-dashboard-notifications'),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Notifikasi Laporan Baru (${summary.unreadNotificationCount})',
                            key: const ValueKey('admin-notification-count'),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (widget.onOpenNotificationsPressed != null)
                          TextButton(
                            key: const ValueKey(
                              'admin-dashboard-open-notifications',
                            ),
                            onPressed: widget.onOpenNotificationsPressed,
                            child: const Text('Buka'),
                          ),
                      ],
                    ),
                    if (summary.unreadNotifications.isEmpty)
                      Text(
                        'Tidak ada notifikasi laporan baru yang belum dibaca.',
                        style: theme.textTheme.bodySmall,
                      )
                    else
                      for (final item in summary.unreadNotifications) ...[
                        const Divider(height: 14),
                        Text(
                          item.title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          item.message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Laporan Terbaru',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (widget.onOpenReportsPressed != null && !summary.isEmpty)
                  TextButton(
                    key: const ValueKey('admin-dashboard-open-reports'),
                    onPressed: widget.onOpenReportsPressed,
                    child: const Text('Data Laporan'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (summary.isEmpty)
              const DashboardEmptyView(
                containerKey: ValueKey('admin-dashboard-empty'),
                title: 'Belum ada laporan di wilayah tugas',
                subtitle:
                    'Laporan masyarakat pada wilayah tugas Anda akan ditampilkan di sini.',
              )
            else
              for (final report in summary.recentReports) ...[
                DashboardReportTile(
                  key: ValueKey('admin-recent-report-${report.id}'),
                  report: report,
                  onTap: widget.onOpenReportPressed == null
                      ? null
                      : () => widget.onOpenReportPressed!(report),
                ),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}
