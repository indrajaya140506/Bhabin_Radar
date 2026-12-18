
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
  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _darkBurgundy = Color(0xFF43091F);
  static const Color _background = Color(0xFFFAF8F9);
  static const Color _textDark = Color(0xFF292329);
  static const Color _textGrey = Color(0xFF817A80);
  static const Color _border = Color(0xFFECE5E9);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AdminReportProvider>().loadReports();
      }
    });
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Laporan',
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
            Icons.description_outlined,
            color: _burgundy,
            size: 25,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const SizedBox(height: 65),
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: _burgundy.withOpacity(0.07),
            borderRadius: BorderRadius.circular(25),
          ),
          child: const Icon(
            Icons.inbox_outlined,
            size: 42,
            color: _burgundy,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Belum Ada Laporan',
          style: TextStyle(
            color: _textDark,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Laporan masyarakat yang tersedia\nakan ditampilkan di sini.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _textGrey,
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildReportCard(dynamic report) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: widget.onOpenDetail == null
              ? null
              : () => widget.onOpenDetail!(report.id),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        report.title,
                        style: const TextStyle(
                          color: _textDark,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          height: 1.4,
                        ),
                      ),
                    ),
                    if (widget.onOpenDetail != null) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: _textGrey,
                        size: 23,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _burgundy.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    report.reportNumber,
                    style: const TextStyle(
                      color: _burgundy,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: _border),
                const SizedBox(height: 13),
                _buildInfoRow(
                  Icons.person_outline_rounded,
                  'Pelapor',
                  _reporterName(report.reporterName),
                ),
                const SizedBox(height: 10),
                _buildInfoRow(
                  Icons.category_outlined,
                  'Kategori',
                  report.category,
                ),
                const SizedBox(height: 10),
                _buildInfoRow(
                  Icons.calendar_today_outlined,
                  'Tanggal',
                  _formatDate(report.createdAt),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text(
                      'Status',
                      style: TextStyle(
                        color: _textGrey,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    _StatusLabel(status: report.status),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 17,
          color: _textGrey,
        ),
        const SizedBox(width: 9),
        SizedBox(
          width: 65,
          child: Text(
            label,
            style: const TextStyle(
              color: _textGrey,
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: _textDark,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminReportProvider>();

    if (provider.isListLoading && provider.reports.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('admin-reports-loading'),
          color: _burgundy,
        ),
      );
    }

    if (provider.listErrorMessage case final message?
        when provider.reports.isEmpty) {
      return Container(
        color: _background,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          children: [
            _buildHeader(),
            const SizedBox(height: 30),
            _LoadError(
              message: message,
              onRetry: provider.loadReports,
              key: const ValueKey('admin-reports-error'),
            ),
          ],
        ),
      );
    }

    if (provider.reports.isEmpty) {
      return Container(
        color: _background,
        child: RefreshIndicator(
          color: _burgundy,
          onRefresh: provider.loadReports,
          child: ListView(
            key: const ValueKey('admin-reports-empty'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              _buildHeader(),
              _buildEmptyState(),
            ],
          ),
        ),
      );
    }

    return Container(
      color: _background,
      child: RefreshIndicator(
        color: _burgundy,
        onRefresh: provider.loadReports,
        child: ListView(
          key: const ValueKey('admin-reports-list'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          children: [
            _buildHeader(),
            const SizedBox(height: 22),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Semua Laporan',
                    style: TextStyle(
                      color: _textDark,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _burgundy.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${provider.reports.length} Laporan',
                    style: const TextStyle(
                      color: _burgundy,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            if (provider.listErrorMessage case final message?)
              _InlineError(message: message),

            for (final report in provider.reports)
              _buildReportCard(report),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({
    required this.message,
    required this.onRetry,
    super.key,
  });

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
            const Icon(
              Icons.error_outline,
              size: 40,
              color: Color(0xFF650D2D),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF292329),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              key: const ValueKey('admin-reports-retry'),
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF650D2D),
              ),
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
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(message),
        ),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalizedStatus = status.toLowerCase();

    Color backgroundColor;
    Color textColor;
    IconData icon;

    if (normalizedStatus.contains('selesai') ||
        normalizedStatus.contains('completed')) {
      backgroundColor = const Color(0xFFEAF5EF);
      textColor = const Color(0xFF39805B);
      icon = Icons.check_circle_outline_rounded;
    } else if (normalizedStatus.contains('tolak') ||
        normalizedStatus.contains('reject')) {
      backgroundColor = const Color(0xFFFFEEEE);
      textColor = const Color(0xFFB64C4C);
      icon = Icons.cancel_outlined;
    } else if (normalizedStatus.contains('proses') ||
        normalizedStatus.contains('progress')) {
      backgroundColor = const Color(0xFFFFF4E5);
      textColor = const Color(0xFFB77935);
      icon = Icons.pending_actions_rounded;
    } else {
      backgroundColor = const Color(0xFFECEFF5);
      textColor = const Color(0xFF557A9C);
      icon = Icons.fiber_new_rounded;
    }

    return Container(
      key: ValueKey('report-status-$status'),
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: textColor,
          ),
          const SizedBox(width: 5),
          Text(
            status,
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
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
