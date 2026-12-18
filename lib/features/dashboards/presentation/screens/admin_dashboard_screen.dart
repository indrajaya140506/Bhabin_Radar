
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
  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _darkBurgundy = Color(0xFF43091F);
  static const Color _background = Color(0xFFFAF8F9);
  static const Color _textDark = Color(0xFF292329);
  static const Color _textGrey = Color(0xFF817A80);
  static const Color _border = Color(0xFFECE5E9);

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
      child: Container(
        color: _background,
        child: RefreshIndicator(
          color: _burgundy,
          onRefresh: () => _reload(context),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            children: [
              // Header Home
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Home',
                      style: TextStyle(
                        color: _darkBurgundy,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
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
                      Icons.admin_panel_settings_rounded,
                      color: _burgundy,
                      size: 25,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Header Dashboard Petugas
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_burgundy, _darkBurgundy],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _burgundy.withOpacity(0.15),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.dashboard_rounded,
                            color: Colors.white,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'BHABIN RADAR',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.3,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.admin_panel_settings_outlined,
                          color: Colors.white70,
                          size: 24,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Dashboard Petugas',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pantau dan kelola laporan masyarakat.',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.13),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: Colors.white,
                            size: 17,
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              'Wilayah Tugas: $regionLabel',
                              key: const ValueKey('admin-dashboard-region'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'Ringkasan Laporan Wilayah',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: _textDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 560 ? 4 : 2;
                  const spacing = 10.0;
                  final itemWidth =
                      (constraints.maxWidth - (spacing * (columns - 1))) /
                          columns;

                  final metrics = [
                    (
                      label: 'Total Laporan',
                      count: summary.totalReports,
                      key: const ValueKey('admin-metric-total'),
                      color: _burgundy,
                      icon: Icons.description_outlined,
                    ),
                    (
                      label: 'Laporan Baru',
                      count: summary.newReportsCount,
                      key: const ValueKey('admin-metric-new'),
                      color: const Color(0xFFB77935),
                      icon: Icons.fiber_new_rounded,
                    ),
                    (
                      label: 'Diproses',
                      count: summary.inProgressCount,
                      key: const ValueKey('admin-metric-in-progress'),
                      color: const Color(0xFF557A9C),
                      icon: Icons.pending_actions_rounded,
                    ),
                    (
                      label: 'Selesai',
                      count: summary.completedCount,
                      key: const ValueKey('admin-metric-completed'),
                      color: const Color(0xFF49846B),
                      icon: Icons.check_circle_outline_rounded,
                    ),
                  ];

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final metric in metrics)
                        SizedBox(
                          width: itemWidth,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: _border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: metric.color.withOpacity(0.09),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Icon(
                                    metric.icon,
                                    color: metric.color,
                                    size: 21,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  '${metric.count}',
                                  key: metric.key,
                                  style: const TextStyle(
                                    color: _textDark,
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  metric.label,
                                  style: const TextStyle(
                                    color: _textGrey,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),

              if (summary.rejectedCount > 0) ...[
                const SizedBox(height: 10),
                Container(
                  key: const ValueKey('admin-metric-rejected-note'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Laporan ditolak: ${summary.rejectedCount}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: const Color(0xFFB64C4C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              Container(
                key: const ValueKey('admin-dashboard-notifications'),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: _burgundy.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(
                            Icons.notifications_none_rounded,
                            color: _burgundy,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Notifikasi Laporan Baru',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: _textDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          key: const ValueKey('admin-notification-count'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _burgundy.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${summary.unreadNotificationCount}',
                            style: const TextStyle(
                              color: _burgundy,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: _border),
                    if (summary.unreadNotifications.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          'Tidak ada notifikasi laporan baru yang belum dibaca.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _textGrey,
                          ),
                        ),
                      )
                    else
                      for (final item in summary.unreadNotifications) ...[
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              margin: const EdgeInsets.only(top: 6),
                              decoration: const BoxDecoration(
                                color: _burgundy,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: _textDark,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.message,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: _textGrey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    if (widget.onOpenNotificationsPressed != null) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          key: const ValueKey(
                            'admin-dashboard-open-notifications',
                          ),
                          onPressed: widget.onOpenNotificationsPressed,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _burgundy,
                            side: const BorderSide(color: _border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text('Buka Notifikasi'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Laporan Terbaru',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: _textDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (widget.onOpenReportsPressed != null && !summary.isEmpty)
                    TextButton(
                      key: const ValueKey('admin-dashboard-open-reports'),
                      onPressed: widget.onOpenReportsPressed,
                      style: TextButton.styleFrom(
                        foregroundColor: _burgundy,
                      ),
                      child: const Text('Data Laporan'),
                    ),
                ],
              ),
              const SizedBox(height: 10),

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
      ),
    );
  }
}
