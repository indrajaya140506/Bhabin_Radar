import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/user_report_repository.dart';
import '../providers/user_report_provider.dart';

class UserReportDetailScreen extends StatefulWidget {
  const UserReportDetailScreen({
    super.key,
    required this.reportId,
    this.autoLoad = true,
  });

  final String reportId;
  final bool autoLoad;

  @override
  State<UserReportDetailScreen> createState() => _UserReportDetailScreenState();
}

class _UserReportDetailScreenState extends State<UserReportDetailScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.autoLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        context.read<UserReportProvider>().loadReportDetail(widget.reportId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserReportProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Laporan'),
        actions: [
          IconButton(
            key: const ValueKey('report-detail-refresh'),
            tooltip: 'Muat ulang detail',
            onPressed: provider.isLoadingDetail
                ? null
                : () => provider.loadReportDetail(widget.reportId),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(child: _buildBody(context, provider)),
    );
  }

  Widget _buildBody(BuildContext context, UserReportProvider provider) {
    if (provider.isLoadingDetail) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('report-detail-loading'),
        ),
      );
    }

    final detail = provider.selectedReport;
    if (detail == null && provider.detailErrorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            key: const ValueKey('report-detail-error'),
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(
                provider.detailErrorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey('report-detail-retry'),
                onPressed: () => provider.loadReportDetail(widget.reportId),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (detail == null) {
      return const Center(
        child: Text(
          'Detail laporan belum tersedia.',
          key: ValueKey('report-detail-empty'),
        ),
      );
    }

    final theme = Theme.of(context);
    return ListView(
      key: const ValueKey('report-detail-content'),
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.reportNumber,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(detail.title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(label: Text(detail.category)),
                    Chip(label: Text(detail.status)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Dikirim: ${_formatDateWita(detail.createdAt)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kronologi Kejadian', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(detail.description, style: theme.textTheme.bodyMedium),
                const Divider(height: 24),
                Text('Lokasi Kejadian', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                if (detail.locationName != null &&
                    detail.locationName!.isNotEmpty) ...[
                  Text(detail.locationName!, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                ],
                Text(
                  'Koordinat: ${detail.latitude.toStringAsFixed(6)}, '
                  '${detail.longitude.toStringAsFixed(6)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Foto Dokumentasi', style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                _PrivateMediaView(
                  signedUrl: provider.signedReportPhotoUrl,
                  errorMessage: provider.reportPhotoErrorMessage,
                  emptyLabel: 'Foto laporan tidak tersedia.',
                  errorKey: const ValueKey('report-detail-photo-error'),
                  imageKey: const ValueKey('report-detail-photo'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Riwayat Tindak Lanjut', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (detail.followUps.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Belum ada catatan tindak lanjut dari petugas.',
                key: ValueKey('report-detail-followups-empty'),
              ),
            ),
          )
        else
          ...detail.followUps.map(
            (followUp) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _FollowUpCard(
                followUp: followUp,
                signedEvidenceUrl: provider.signedEvidenceUrls[followUp.id],
                evidenceError: provider.evidenceErrorMessages[followUp.id],
              ),
            ),
          ),
      ],
    );
  }
}

class _FollowUpCard extends StatelessWidget {
  const _FollowUpCard({
    required this.followUp,
    required this.signedEvidenceUrl,
    required this.evidenceError,
  });

  final UserReportFollowUp followUp;
  final String? signedEvidenceUrl;
  final String? evidenceError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: ValueKey('report-followup-${followUp.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  followUp.status,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _formatDateWita(followUp.createdAt),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            if (followUp.notes != null &&
                followUp.notes!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(followUp.notes!, style: theme.textTheme.bodyMedium),
            ],
            if (followUp.evidenceUrl != null &&
                followUp.evidenceUrl!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              _PrivateMediaView(
                signedUrl: signedEvidenceUrl,
                errorMessage: evidenceError,
                emptyLabel: 'Foto tindak lanjut tidak tersedia.',
                errorKey: ValueKey(
                  'report-followup-photo-error-${followUp.id}',
                ),
                imageKey: ValueKey('report-followup-photo-${followUp.id}'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PrivateMediaView extends StatelessWidget {
  const _PrivateMediaView({
    required this.signedUrl,
    required this.errorMessage,
    required this.emptyLabel,
    required this.errorKey,
    required this.imageKey,
  });

  final String? signedUrl;
  final String? errorMessage;
  final String emptyLabel;
  final Key errorKey;
  final Key imageKey;

  @override
  Widget build(BuildContext context) {
    if (errorMessage case final error?) {
      return Text(
        error,
        key: errorKey,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      );
    }
    if (signedUrl == null || signedUrl!.isEmpty) {
      return Text(emptyLabel);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        signedUrl!,
        key: imageKey,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Text(
          'Gagal menampilkan foto privat.',
          key: errorKey,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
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
