
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/user_report_repository.dart';
import '../providers/user_report_provider.dart';
import 'user_report_detail_screen.dart';

class ReportHistoryScreen extends StatefulWidget {
  const ReportHistoryScreen({
    super.key,
    this.onSelectReport,
    this.autoLoad = true,
  });

  final ValueChanged<String>? onSelectReport;
  final bool autoLoad;

  @override
  State<ReportHistoryScreen> createState() => _ReportHistoryScreenState();
}

class _ReportHistoryScreenState extends State<ReportHistoryScreen> {
  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _background = Color(0xFFFAF8F9);
  static const Color _textSecondary = Color(0xFF898389);

  @override
  void initState() {
    super.initState();
    if (widget.autoLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        final provider = context.read<UserReportProvider>();
        if (provider.reports.isEmpty && !provider.isLoadingHistory) {
          provider.loadHistory();
        }
      });
    }
  }

  void _openDetail(UserReportProvider provider, String reportId) {
    if (widget.onSelectReport case final callback?) {
      callback(reportId);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider<UserReportProvider>.value(
          value: provider,
          child: UserReportDetailScreen(reportId: reportId),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserReportProvider>();

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Riwayat Laporan',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: _burgundy,
          ),
        ),
        actions: [
          IconButton(
            key: const ValueKey('report-history-refresh'),
            tooltip: 'Muat ulang riwayat',
            onPressed: provider.isLoadingHistory ? null : provider.loadHistory,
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

  Widget _buildBody(BuildContext context, UserReportProvider provider) {
    if (provider.isLoadingHistory && provider.reports.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('report-history-loading'),
          color: _burgundy,
          strokeWidth: 2.5,
        ),
      );
    }

    if (provider.historyErrorMessage != null && provider.reports.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            key: const ValueKey('report-history-error'),
            mainAxisSize: MainAxisSize.min,
            children: [
              _EmptyStateIcon(icon: Icons.cloud_off_outlined),
              const SizedBox(height: 18),
              const Text(
                'Gagal Memuat Riwayat',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF292529),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                provider.historyErrorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: _textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                key: const ValueKey('report-history-retry'),
                onPressed: provider.loadHistory,
                style: _primaryButtonStyle(),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.reports.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            key: const ValueKey('report-history-empty'),
            mainAxisSize: MainAxisSize.min,
            children: [
              _EmptyStateIcon(icon: Icons.description_outlined),
              const SizedBox(height: 18),
              const Text(
                'Belum Ada Laporan',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF292529),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Laporan yang kamu kirim akan muncul di halaman ini.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: _textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: provider.loadHistory,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Muat Ulang'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _burgundy,
                  side: BorderSide(
                    color: _burgundy.withOpacity(0.25),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: _burgundy,
      onRefresh: provider.loadHistory,
      child: ListView(
        key: const ValueKey('report-history-list'),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _burgundy,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Riwayat Pengaduan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Pantau perkembangan laporan yang telah kamu kirim.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.history_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daftar Laporan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF292529),
                  ),
                ),
              ),
              Text(
                '${provider.reports.length} Laporan',
                style: const TextStyle(
                  fontSize: 12,
                  color: _textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          for (int index = 0; index < provider.reports.length; index++) ...[
            _ReportSummaryCard(
              report: provider.reports[index],
              onTap: () => _openDetail(
                provider,
                provider.reports[index].id,
              ),
            ),
            if (index != provider.reports.length - 1)
              const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  ButtonStyle _primaryButtonStyle() {
    return FilledButton.styleFrom(
      backgroundColor: _burgundy,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 13,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

class _ReportSummaryCard extends StatelessWidget {
  const _ReportSummaryCard({
    required this.report,
    required this.onTap,
  });

  final UserReportSummary report;
  final VoidCallback onTap;

  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _textSecondary = Color(0xFF898389);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEFECEF),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('report-history-item-${report.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        report.reportNumber,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _burgundy,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    _StatusBadge(status: report.status),
                  ],
                ),
                const SizedBox(height: 13),
                Text(
                  report.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF292529),
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 14),
                const Divider(
                  height: 1,
                  color: Color(0xFFF0EDEF),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.category_outlined,
                      size: 15,
                      color: _textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        report.category,
                        style: const TextStyle(
                          fontSize: 12,
                          color: _textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: _textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatDateWita(report.createdAt),
                      style: const TextStyle(
                        fontSize: 11,
                        color: _textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lihat Detail',
                        style: TextStyle(
                          fontSize: 12,
                          color: _burgundy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 5),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: _burgundy,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor, icon) = switch (status) {
      'Selesai' => (
          const Color(0xFFE6F4EA),
          const Color(0xFF237A43),
          Icons.check_circle_outline_rounded,
        ),
      'Ditolak' => (
          const Color(0xFFFCE8E8),
          const Color(0xFFB3261E),
          Icons.cancel_outlined,
        ),
      'Sedang Diproses' || 'Dalam Penanganan' => (
          const Color(0xFFFFF2DD),
          const Color(0xFF986000),
          Icons.access_time_rounded,
        ),
      _ => (
          const Color(0xFFF0EFF1),
          const Color(0xFF66616A),
          Icons.info_outline_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fgColor),
          const SizedBox(width: 5),
          Text(
            status,
            style: TextStyle(
              color: fgColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyStateIcon extends StatelessWidget {
  const _EmptyStateIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: const Color(0xFF650D2D).withOpacity(0.07),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Icon(
        icon,
        size: 34,
        color: const Color(0xFF650D2D),
      ),
    );
  }
}

String _formatDateWita(DateTime dateTime) {
  final wita = dateTime.toUtc().add(const Duration(hours: 8));
  final day = wita.day.toString().padLeft(2, '0');
  final month = wita.month.toString().padLeft(2, '0');
  final year = wita.year.toString();
  final hour = wita.hour.toString().padLeft(2, '0');
  final minute = wita.minute.toString().padLeft(2, '0');
  return '$day/$month/$year $hour:$minute WITA';
}
