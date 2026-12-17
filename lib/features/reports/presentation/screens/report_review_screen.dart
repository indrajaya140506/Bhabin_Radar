import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/services/image_picker_service.dart';
import '../providers/report_provider.dart';

class ReportReviewScreen extends StatelessWidget {
  const ReportReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReportProvider>();
    final report = provider.submittedReport;
    final coordinates = provider.coordinates;
    return Scaffold(
      key: const ValueKey('report-review-screen'),
      appBar: AppBar(title: const Text('Tinjau Laporan')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ReviewField(label: 'Judul', value: provider.title),
            _ReviewField(label: 'Kategori', value: provider.category ?? ''),
            _ReviewField(label: 'Kronologi', value: provider.description),
            const SizedBox(height: 8),
            Text(
              'Foto (${provider.photos.length})',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (final photo in provider.photos) _PhotoPreview(photo: photo),
            const SizedBox(height: 8),
            _ReviewField(
              label: 'Koordinat',
              value: coordinates == null
                  ? 'Lokasi GPS belum tersedia.'
                  : '${coordinates.latitude.toStringAsFixed(6)}, '
                        '${coordinates.longitude.toStringAsFixed(6)}',
            ),
            if (provider.errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  provider.errorMessage!,
                  key: const ValueKey('report-review-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (provider.status == ReportProviderStatus.success &&
                report != null)
              Card(
                key: const ValueKey('report-review-success'),
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Laporan berhasil dikirim.\n'
                    'Nomor laporan: ${report.reportNumber}',
                    key: const ValueKey('report-success-message'),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            OutlinedButton(
              key: const ValueKey('report-review-back-button'),
              onPressed: provider.isLoading || report != null
                  ? null
                  : () => Navigator.of(context).pop(),
              child: const Text('Kembali untuk Mengedit'),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const ValueKey('report-review-submit-button'),
              onPressed: provider.isLoading || report != null
                  ? null
                  : provider.submit,
              child: provider.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Kirim Laporan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewField extends StatelessWidget {
  const _ReviewField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.photo});

  final PickedPhoto photo;

  @override
  Widget build(BuildContext context) {
    final name = photo.path.replaceAll('\\', '/').split('/').last;
    final bytes = photo.bytes;
    return Card(
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: bytes == null || bytes.isEmpty
              ? const SizedBox(
                  width: 56,
                  height: 56,
                  child: Icon(Icons.image_outlined),
                )
              : Image.memory(
                  bytes,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox(
                    width: 56,
                    height: 56,
                    child: Icon(Icons.image_outlined),
                  ),
                ),
        ),
        title: Text(name),
        subtitle: Text(
          '${(photo.sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB',
        ),
      ),
    );
  }
}
