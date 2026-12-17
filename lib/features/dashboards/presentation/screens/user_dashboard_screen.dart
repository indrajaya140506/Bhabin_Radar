import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/models/profile.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../models/dashboard_summary.dart';
import '../providers/user_dashboard_provider.dart';
import '../widgets/dashboard_shared_widgets.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({
    super.key,
    this.profile,
    this.autoLoad = true,
    this.onCreateReportPressed,
    this.onViewHistoryPressed,
    this.onOpenReportPressed,
  });

  final Profile? profile;
  final bool autoLoad;
  final VoidCallback? onCreateReportPressed;
  final VoidCallback? onViewHistoryPressed;
  final ValueChanged<DashboardReportItem>? onOpenReportPressed;

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  UserDashboardProvider? _loadRequestedBy;
  String? _loadRequestedForUser;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.autoLoad) {
      return;
    }

    final Profile? profile;
    if (widget.profile != null) {
      profile = widget.profile;
    } else {
      try {
        profile = Provider.of<AuthProvider>(context).profile;
      } on ProviderNotFoundException {
        return;
      }
    }
    if (profile == null) {
      return;
    }
    final loadedProfile = profile;

    final provider = context.read<UserDashboardProvider>();
    if (identical(provider, _loadRequestedBy) &&
        loadedProfile.id == _loadRequestedForUser) {
      return;
    }

    _loadRequestedBy = provider;
    _loadRequestedForUser = loadedProfile.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          identical(context.read<UserDashboardProvider>(), provider)) {
        provider.load(loadedProfile);
      }
    });
  }

  Profile? _resolveProfile(BuildContext context) {
    if (widget.profile != null) {
      return widget.profile;
    }
    try {
      return Provider.of<AuthProvider>(context, listen: false).profile;
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _reload(BuildContext context) async {
    final profile = _resolveProfile(context);
    if (profile != null) {
      await context.read<UserDashboardProvider>().load(profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserDashboardProvider>();
    final profile = _resolveProfile(context);

    if (provider.isLoading ||
        (_loadRequestedBy != null &&
            provider.summary == null &&
            provider.errorMessage == null)) {
      return const DashboardLoadingView(
        indicatorKey: ValueKey('user-dashboard-loading'),
      );
    }

    if (provider.errorMessage case final error?) {
      return DashboardErrorView(
        containerKey: const ValueKey('user-dashboard-error'),
        retryButtonKey: const ValueKey('user-dashboard-retry'),
        message: error,
        onRetry: profile == null ? null : () => _reload(context),
      );
    }

    final summary = provider.summary;
    if (summary == null) {
      return DashboardErrorView(
        containerKey: const ValueKey('user-dashboard-uninitialized'),
        retryButtonKey: const ValueKey('user-dashboard-retry'),
        message: 'Data dashboard belum dimuat.',
        onRetry: profile == null ? null : () => _reload(context),
      );
    }

    final theme = Theme.of(context);
    return SafeArea(
      key: const ValueKey('user-dashboard-screen'),
      child: RefreshIndicator(
        onRefresh: () => _reload(context),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Halo, ${summary.fullName}',
                      key: const ValueKey('user-dashboard-greeting'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Laporkan kejadian di sekitar Anda kepada petugas Bhabinkamtibmas.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      key: const ValueKey('user-dashboard-create-report'),
                      onPressed: widget.onCreateReportPressed,
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Buat Laporan'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ringkasan Laporan Saya',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 560 ? 3 : 2;
                final spacing = 10.0;
                final itemWidth =
                    (constraints.maxWidth - (spacing * (columns - 1))) /
                    columns;
                final metrics = [
                  (
                    label: 'Total Laporan',
                    count: summary.totalReports,
                    key: const ValueKey('user-metric-total'),
                    color: theme.colorScheme.primary,
                  ),
                  (
                    label: 'Menunggu Verifikasi',
                    count: summary.pendingCount,
                    key: const ValueKey('user-metric-pending'),
                    color: theme.colorScheme.secondary,
                  ),
                  (
                    label: 'Sedang Diproses',
                    count: summary.beingProcessedCount,
                    key: const ValueKey('user-metric-being-processed'),
                    color: theme.colorScheme.primary,
                  ),
                  (
                    label: 'Dalam Penanganan',
                    count: summary.beingHandledCount,
                    key: const ValueKey('user-metric-being-handled'),
                    color: theme.colorScheme.tertiary,
                  ),
                  (
                    label: 'Selesai',
                    count: summary.completedCount,
                    key: const ValueKey('user-metric-completed'),
                    color: theme.colorScheme.primary,
                  ),
                  (
                    label: 'Ditolak',
                    count: summary.rejectedCount,
                    key: const ValueKey('user-metric-rejected'),
                    color: theme.colorScheme.error,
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
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Laporan Terakhir',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (widget.onViewHistoryPressed != null && !summary.isEmpty)
                  TextButton(
                    key: const ValueKey('user-dashboard-view-history'),
                    onPressed: widget.onViewHistoryPressed,
                    child: const Text('Lihat Semua'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (summary.isEmpty)
              const DashboardEmptyView(
                containerKey: ValueKey('user-dashboard-empty'),
                title: 'Belum ada laporan',
                subtitle:
                    'Laporan yang Anda kirim akan muncul di sini beserta status penanganannya.',
              )
            else
              for (final report in summary.recentReports) ...[
                DashboardReportTile(
                  key: ValueKey('user-recent-report-${report.id}'),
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
