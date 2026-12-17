import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/admin_report_provider.dart';

class AdminReportListScreen extends StatefulWidget {
  const AdminReportListScreen({super.key, this.onOpenDetail});

  final ValueChanged<String>? onOpenDetail;

  @override
  State<AdminReportListScreen> createState() => _AdminReportListScreenState();
}

class _AdminReportListScreenState extends State<AdminReportListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AdminReportProvider>().loadReports();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminReportProvider>();
    if (provider.isListLoading && provider.reports.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('admin-reports-loading'),
        ),
      );
    }
    if (provider.listErrorMessage case final message?
        when provider.reports.isEmpty) {
      return _LoadError(
        message: message,
        onRetry: provider.loadReports,
        key: const ValueKey('admin-reports-error'),
      );
    }
    if (provider.reports.isEmpty) {
      return RefreshIndicator(
        onRefresh: provider.loadReports,
        child: ListView(
          key: const ValueKey('admin-reports-empty'),
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 180),
            Icon(Icons.inbox_outlined, size: 48),
            SizedBox(height: 12),
            Center(child: Text('Belum ada laporan yang dapat ditampilkan.')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadReports,
      child: ListView(
        key: const ValueKey('admin-reports-list'),
        padding: const EdgeInsets.all(16),
        children: [
          if (provider.listErrorMessage case final message?)
            _InlineError(message: message),
          for (final report in provider.reports)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                key: ValueKey('admin-report-${report.id}'),
                contentPadding: const EdgeInsets.all(16),
                title: Text(report.title),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(report.reportNumber),
                      Text('Pelapor: ${_reporterName(report.reporterName)}'),
                      Text('Kategori: ${report.category}'),
                      Text(_formatDate(report.createdAt)),
                      const SizedBox(height: 8),
                      _StatusLabel(status: report.status),
                    ],
                  ),
                ),
                trailing: widget.onOpenDetail == null
                    ? null
                    : const Icon(Icons.chevron_right),
                onTap: widget.onOpenDetail == null
                    ? null
                    : () => widget.onOpenDetail!(report.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(
              key: const ValueKey('admin-reports-retry'),
              onPressed: onRetry,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
        child: Padding(padding: const EdgeInsets.all(12), child: Text(message)),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Chip(
      key: ValueKey('report-status-$status'),
      label: Text(status),
      visualDensity: VisualDensity.compact,
    );
  }
}

String _reporterName(String name) =>
    name.trim().isEmpty ? 'Nama belum tersedia' : name;

String _formatDate(DateTime dateTime) {
  final local = dateTime.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}
