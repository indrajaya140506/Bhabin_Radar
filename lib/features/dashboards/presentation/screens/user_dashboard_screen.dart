
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../auth/models/profile.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../models/dashboard_summary.dart';
import '../providers/user_dashboard_provider.dart';
import '../widgets/dashboard_shared_widgets.dart';

const Color _burgundy = Color(0xFF650D2D);
const Color _burgundyDark = Color(0xFF43091F);
const Color _burgundyLight = Color(0xFFF7EAF0);
const Color _background = Color(0xFFFAF8F9);
const Color _textPrimary = Color(0xFF292329);
const Color _textSecondary = Color(0xFF8A8186);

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

    if (!widget.autoLoad) return;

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

    if (profile == null) return;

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
      return Provider.of<AuthProvider>(
        context,
        listen: false,
      ).profile;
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

  Widget _buildDashboardHeader() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.75),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Home',
                  style: TextStyle(
                    fontFamily: 'SF Pro Display',
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: _burgundy,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              Image.asset(
                'assets/images/logo_bhabin_radar.png',
                width: 32,
                height: 32,
                fit: BoxFit.contain,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserDashboardProvider>();
    final profile = _resolveProfile(context);

    final originalTheme = Theme.of(context);

    final dashboardTheme = originalTheme.copyWith(
      scaffoldBackgroundColor: _background,
      colorScheme: originalTheme.colorScheme.copyWith(
        primary: _burgundy,
        onPrimary: Colors.white,
        secondary: const Color(0xFF956074),
      ),
      textTheme: originalTheme.textTheme.apply(
        fontFamily: 'SF Pro Display',
        bodyColor: _textPrimary,
        displayColor: _textPrimary,
      ),
    );

    return Theme(
      data: dashboardTheme,
      child: Builder(
        builder: (context) {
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

          return Container(
            color: _background,
            child: SafeArea(
              key: const ValueKey('user-dashboard-screen'),
              child: RefreshIndicator(
                color: _burgundy,
                backgroundColor: Colors.white,
                onRefresh: () => _reload(context),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                  children: [
                    // HEADER DASHBOARD
                    _buildDashboardHeader(),

                    const SizedBox(height: 20),

                    // HEADER SAPAAN
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            _burgundy,
                            _burgundyDark,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: _burgundy.withOpacity(0.16),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: const Icon(
                                  Icons.waving_hand_rounded,
                                  color: Colors.white,
                                  size: 23,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.13),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: const Text(
                                  'BHABIN RADAR',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'Halo, ${summary.fullName}',
                            key: const ValueKey(
                              'user-dashboard-greeting',
                            ),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 25,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            'Mari bersama menjaga keamanan dan ketertiban lingkungan.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.82),
                              height: 1.5,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton.icon(
                              key: const ValueKey(
                                'user-dashboard-create-report',
                              ),
                              onPressed: widget.onCreateReportPressed,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: _burgundy,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(
                                Icons.add_circle_outline_rounded,
                                size: 19,
                              ),
                              label: const Text(
                                'Buat Laporan',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // SECTION STATISTIK
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 21,
                          decoration: BoxDecoration(
                            color: _burgundy,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Ringkasan Laporan',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns =
                            constraints.maxWidth >= 560 ? 3 : 2;
                        const spacing = 12.0;

                        final itemWidth =
                            (constraints.maxWidth -
                                (spacing * (columns - 1))) /
                            columns;

                        final metrics = [
                          (
                            label: 'Total Laporan',
                            count: summary.totalReports,
                            key: const ValueKey('user-metric-total'),
                            icon: Icons.assignment_outlined,
                          ),
                          (
                            label: 'Menunggu Verifikasi',
                            count: summary.pendingCount,
                            key: const ValueKey('user-metric-pending'),
                            icon: Icons.hourglass_empty_rounded,
                          ),
                          (
                            label: 'Sedang Diproses',
                            count: summary.beingProcessedCount,
                            key: const ValueKey(
                              'user-metric-being-processed',
                            ),
                            icon: Icons.sync_rounded,
                          ),
                          (
                            label: 'Dalam Penanganan',
                            count: summary.beingHandledCount,
                            key: const ValueKey(
                              'user-metric-being-handled',
                            ),
                            icon: Icons.handyman_outlined,
                          ),
                          (
                            label: 'Selesai',
                            count: summary.completedCount,
                            key: const ValueKey('user-metric-completed'),
                            icon: Icons.check_circle_outline_rounded,
                          ),
                          (
                            label: 'Ditolak',
                            count: summary.rejectedCount,
                            key: const ValueKey('user-metric-rejected'),
                            icon: Icons.cancel_outlined,
                          ),
                        ];

                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final metric in metrics)
                              SizedBox(
                                width: itemWidth,
                                child: _UserMetricCard(
                                  label: metric.label,
                                  count: metric.count,
                                  valueKey: metric.key,
                                  icon: metric.icon,
                                ),
                              ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 30),

                    // SECTION LAPORAN TERAKHIR
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 21,
                              decoration: BoxDecoration(
                                color: _burgundy,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Laporan Terakhir',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ],
                        ),
                        if (widget.onViewHistoryPressed != null &&
                            !summary.isEmpty)
                          TextButton(
                            key: const ValueKey(
                              'user-dashboard-view-history',
                            ),
                            onPressed: widget.onViewHistoryPressed,
                            style: TextButton.styleFrom(
                              foregroundColor: _burgundy,
                            ),
                            child: const Text(
                              'Lihat Semua',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 14),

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
                          key: ValueKey(
                            'user-recent-report-${report.id}',
                          ),
                          report: report,
                          onTap: widget.onOpenReportPressed == null
                              ? null
                              : () => widget.onOpenReportPressed!(report),
                        ),
                        const SizedBox(height: 10),
                      ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// WIDGET KARTU STATISTIK
class _UserMetricCard extends StatelessWidget {
  const _UserMetricCard({
    required this.label,
    required this.count,
    required this.valueKey,
    required this.icon,
  });

  final String label;
  final int count;
  final Key valueKey;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 12, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEFE8EB),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A172A).withOpacity(0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: _burgundyLight,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: _burgundy,
              size: 19,
            ),
          ),
          const SizedBox(height: 17),
          Text(
            count.toString(),
            key: valueKey,
            style: const TextStyle(
              fontFamily: 'SF Pro Display',
              fontSize: 27,
              fontWeight: FontWeight.w700,
              color: _burgundy,
              height: 1.1,
              letterSpacing: -0.7,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'SF Pro Display',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
