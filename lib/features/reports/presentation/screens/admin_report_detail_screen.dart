import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/admin_report_provider.dart';

class AdminReportDetailScreen extends StatefulWidget {
  const AdminReportDetailScreen({
    super.key,
    required this.reportId,
    this.onOpenFollowUp,
  });

  final String reportId;
  final ValueChanged<String>? onOpenFollowUp;

  @override
  State<AdminReportDetailScreen> createState() =>
      _AdminReportDetailScreenState();
}

class _AdminReportDetailScreenState extends State<AdminReportDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AdminReportProvider>().loadReport(widget.reportId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminReportProvider>();
    if (provider.isDetailLoading) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('admin-report-detail-loading'),
        ),
      );
    }
    if (provider.detailErrorMessage case final message?) {
      return _DetailError(
        message: message,
        onRetry: () => provider.loadReport(widget.reportId),
      );
    }
    final report = provider.selectedReport;
    if (report == null) {
      return const Center(child: Text('Detail laporan tidak tersedia.'));
    }

    return ListView(
      key: const ValueKey('admin-report-detail'),
      padding: const EdgeInsets.all(16),
      children: [
        Text(report.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(report.reportNumber),
        const SizedBox(height: 16),
        _DetailRow(label: 'Pelapor', value: report.reporterName),
        _DetailRow(label: 'Kategori', value: report.category),
        _DetailRow(label: 'Tanggal', value: _formatDate(report.createdAt)),
        _DetailRow(label: 'Status', value: report.status),
        _DetailRow(
          label: 'Kronologi',
          value: report.description,
          valueKey: const ValueKey('admin-report-description'),
        ),
        _DetailRow(
          label: 'Koordinat',
          value: '${report.latitude}, ${report.longitude}',
          valueKey: const ValueKey('admin-report-coordinates'),
        ),
        if (report.locationName case final locationName?
            when locationName.isNotEmpty)
          _DetailRow(label: 'Lokasi', value: locationName),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Foto laporan',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (provider.isLoadingPhotos)
                  const Center(
                    child: CircularProgressIndicator(
                      key: ValueKey('admin-report-photos-loading'),
                    ),
                  )
                else if (provider.photoErrorMessage case final message?)
                  Text(
                    message,
                    key: const ValueKey('admin-report-photos-error'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  )
                else if (provider.reportPhotos.isEmpty)
                  const Text(
                    'Foto laporan tidak tersedia.',
                    key: ValueKey('admin-report-photos-empty'),
                  )
                else
                  for (final photo in provider.reportPhotos) ...[
                    if (photo.displayOrder > 1) const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        photo.signedUrl,
                        key: ValueKey('admin-report-photo-${photo.id}'),
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) {
                            return child;
                          }
                          final expectedBytes = progress.expectedTotalBytes;
                          return SizedBox(
                            height: 220,
                            child: Center(
                              child: CircularProgressIndicator(
                                value: expectedBytes == null
                                    ? null
                                    : progress.cumulativeBytesLoaded /
                                          expectedBytes,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          debugPrint(
                            '[AdminReportPhotos] Image.network failed; '
                            'signed URL may have expired or been denied.',
                          );
                          return const Text(
                            'Foto tidak dapat ditampilkan. Muat ulang detail laporan.',
                            key: ValueKey('admin-report-photo-render-error'),
                          );
                        },
                      ),
                    ),
                  ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const ValueKey('admin-report-follow-up'),
          onPressed: widget.onOpenFollowUp == null
              ? null
              : () => widget.onOpenFollowUp!(report.id),
          icon: const Icon(Icons.add_comment_outlined),
          label: const Text('Tindak lanjut'),
        ),
        const SizedBox(height: 20),
        Text(
          'Riwayat tindak lanjut',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (provider.isLoadingUpdates)
          const Center(
            child: CircularProgressIndicator(
              key: ValueKey('admin-report-updates-loading'),
            ),
          )
        else if (provider.updatesErrorMessage case final message?)
          Text(
            message,
            key: const ValueKey('admin-report-updates-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          )
        else if (provider.reportUpdates.isEmpty)
          const Text(
            'Belum ada catatan tindak lanjut.',
            key: ValueKey('admin-report-updates-empty'),
          )
        else
          for (final update in provider.reportUpdates)
            Card(
              key: ValueKey('admin-report-update-${update.id}'),
              child: ListTile(
                title: Text(update.status),
                subtitle: Text(
                  '${update.notes?.trim().isNotEmpty == true ? '${update.notes}\n' : ''}'
                  '${_formatDate(update.createdAt)}',
                ),
              ),
            ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.valueKey});

  final String label;
  final String value;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(value, key: valueKey),
        ],
      ),
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});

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
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(
              key: const ValueKey('admin-report-detail-retry'),
              onPressed: onRetry,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime dateTime) {
  final local = dateTime.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}
