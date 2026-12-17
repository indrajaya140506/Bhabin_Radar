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
      appBar: AppBar(
        title: const Text('Riwayat Laporan'),
        actions: [
          IconButton(
            key: const ValueKey('report-history-refresh'),
            tooltip: 'Muat ulang riwayat',
            onPressed: provider.isLoadingHistory ? null : provider.loadHistory,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(child: _buildBody(context, provider)),
    );
  }

  Widget _buildBody(BuildContext context, UserReportProvider provider) {
    if (provider.isLoadingHistory && provider.reports.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('report-history-loading'),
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
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(
                provider.historyErrorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey('report-history-retry'),
                onPressed: provider.loadHistory,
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
              const Icon(Icons.inbox_outlined, size: 48),
              const SizedBox(height: 12),
              const Text(
                'Belum ada laporan yang Anda kirim.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: provider.loadHistory,
                child: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadHistory,
      child: ListView.separated(
        key: const ValueKey('report-history-list'),
        padding: const EdgeInsets.all(16),
        itemCount: provider.reports.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final report = provider.reports[index];
          return _ReportSummaryCard(
            report: report,
            onTap: () => _openDetail(provider, report.id),
          );
        },
      ),
    );
  }
}

class _ReportSummaryCard extends StatelessWidget {
  const _ReportSummaryCard({required this.report, required this.onTap});

  final UserReportSummary report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        key: ValueKey('report-history-item-${report.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    report.reportNumber,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _StatusBadge(status: report.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                report.title,
                style: theme.textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      report.category,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  Text(
                    _formatDateWita(report.createdAt),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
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
    final scheme = Theme.of(context).colorScheme;
    final (bgColor, fgColor) = switch (status) {
      'Selesai' => (Colors.green.shade100, Colors.green.shade900),
      'Ditolak' => (scheme.errorContainer, scheme.onErrorContainer),
      'Diverifikasi' ||
      'Sedang Diproses' ||
      'Dalam Penanganan' ||
      'Diproses' => (scheme.primaryContainer, scheme.onPrimaryContainer),
      _ => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: fgColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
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
