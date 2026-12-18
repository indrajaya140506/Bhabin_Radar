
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
        context.read<AdminReportProvider>().loadReport(widget.reportId);
      }
    });
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Detail Laporan',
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

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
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
                  color: _burgundy.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: _burgundy,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  color: _textDark,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required String label,
    required String value,
    IconData? icon,
    Key? valueKey,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 17, color: _textGrey),
            const SizedBox(width: 10),
          ],
          SizedBox(
            width: 95,
            child: Text(
              label,
              style: const TextStyle(
                color: _textGrey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              key: valueKey,
              style: const TextStyle(
                color: _textDark,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatus(String status) {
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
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

  Widget _buildPhotoSection(AdminReportProvider provider) {
    return _buildSectionCard(
      title: 'Foto Laporan',
      icon: Icons.photo_library_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (provider.isLoadingPhotos)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  key: ValueKey('admin-report-photos-loading'),
                  color: _burgundy,
                ),
              ),
            )
          else if (provider.photoErrorMessage case final message?)
            Text(
              message,
              key: const ValueKey('admin-report-photos-error'),
              style: const TextStyle(color: Colors.red),
            )
          else if (provider.reportPhotos.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Foto laporan tidak tersedia.',
                  key: ValueKey('admin-report-photos-empty'),
                  style: TextStyle(
                    color: _textGrey,
                    fontSize: 13,
                  ),
                ),
              ),
            )
          else
            for (final photo in provider.reportPhotos) ...[
              if (photo.displayOrder > 1) const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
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
                          color: _burgundy,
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

                    return Container(
                      height: 150,
                      width: double.infinity,
                      color: _background,
                      child: const Center(
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            'Foto tidak dapat ditampilkan. Muat ulang detail laporan.',
                            key: ValueKey('admin-report-photo-render-error'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _textGrey,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
        ],
      ),
    );
  }

  Widget _buildUpdateHistory(AdminReportProvider provider) {
    return _buildSectionCard(
      title: 'Riwayat Tindak Lanjut',
      icon: Icons.history_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (provider.isLoadingUpdates)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(
                  key: ValueKey('admin-report-updates-loading'),
                  color: _burgundy,
                ),
              ),
            )
          else if (provider.updatesErrorMessage case final message?)
            Text(
              message,
              key: const ValueKey('admin-report-updates-error'),
              style: const TextStyle(color: Colors.red, fontSize: 13),
            )
          else if (provider.reportUpdates.isEmpty)
            const Text(
              'Belum ada catatan tindak lanjut.',
              key: ValueKey('admin-report-updates-empty'),
              style: TextStyle(
                color: _textGrey,
                fontSize: 13,
              ),
            )
          else
            for (final update in provider.reportUpdates)
              Container(
                key: ValueKey('admin-report-update-${update.id}'),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: _background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(top: 5),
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
                            update.status,
                            style: const TextStyle(
                              color: _textDark,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (update.notes?.trim().isNotEmpty == true) ...[
                            const SizedBox(height: 6),
                            Text(
                              update.notes!,
                              style: const TextStyle(
                                color: _textGrey,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ],
                          const SizedBox(height: 7),
                          Text(
                            _formatDate(update.createdAt),
                            style: const TextStyle(
                              color: _textGrey,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminReportProvider>();

    if (provider.isDetailLoading) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('admin-report-detail-loading'),
          color: _burgundy,
        ),
      );
    }

    if (provider.detailErrorMessage case final message?) {
      return Container(
        color: _background,
        child: _DetailError(
          message: message,
          onRetry: () => provider.loadReport(widget.reportId),
        ),
      );
    }

    final report = provider.selectedReport;

    if (report == null) {
      return const Center(
        child: Text('Detail laporan tidak tersedia.'),
      );
    }

    return Container(
      color: _background,
      child: ListView(
        key: const ValueKey('admin-report-detail'),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        children: [
          _buildHeader(),
          const SizedBox(height: 22),

          // Informasi utama laporan
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_burgundy, _darkBurgundy],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.reportNumber,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  report.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                _buildStatus(report.status),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Informasi laporan
          _buildSectionCard(
            title: 'Informasi Laporan',
            icon: Icons.info_outline_rounded,
            child: Column(
              children: [
                _buildInfoItem(
                  label: 'Pelapor',
                  value: report.reporterName,
                  icon: Icons.person_outline_rounded,
                ),
                _buildInfoItem(
                  label: 'Kategori',
                  value: report.category,
                  icon: Icons.category_outlined,
                ),
                _buildInfoItem(
                  label: 'Tanggal',
                  value: _formatDate(report.createdAt),
                  icon: Icons.calendar_today_outlined,
                ),
                _buildInfoItem(
                  label: 'Status',
                  value: report.status,
                  icon: Icons.flag_outlined,
                ),
                if (report.locationName case final locationName?
                    when locationName.isNotEmpty)
                  _buildInfoItem(
                    label: 'Lokasi',
                    value: locationName,
                    icon: Icons.location_on_outlined,
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Kronologi
          _buildSectionCard(
            title: 'Kronologi Kejadian',
            icon: Icons.article_outlined,
            child: SizedBox(
              width: double.infinity,
              child: Text(
                report.description,
                key: const ValueKey('admin-report-description'),
                style: const TextStyle(
                  color: _textDark,
                  fontSize: 13,
                  height: 1.7,
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Koordinat
          _buildSectionCard(
            title: 'Lokasi Koordinat',
            icon: Icons.location_on_outlined,
            child: Container(
              key: const ValueKey('admin-report-coordinates'),
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: _background,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                '${report.latitude}, ${report.longitude}',
                style: const TextStyle(
                  color: _textDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Foto laporan
          _buildPhotoSection(provider),

          const SizedBox(height: 20),

          // Tombol tindak lanjut
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              key: const ValueKey('admin-report-follow-up'),
              onPressed: widget.onOpenFollowUp == null
                  ? null
                  : () => widget.onOpenFollowUp!(report.id),
              style: FilledButton.styleFrom(
                backgroundColor: _burgundy,
                foregroundColor: Colors.white,
                disabledBackgroundColor: _burgundy.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.add_comment_outlined, size: 19),
              label: const Text(
                'Tindak Lanjut',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Riwayat tindak lanjut
          _buildUpdateHistory(provider),
        ],
      ),
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({
    required this.message,
    required this.onRetry,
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
              key: const ValueKey('admin-report-detail-retry'),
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

String _formatDate(DateTime dateTime) {
  final local = dateTime.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');

  return '$day/$month/${local.year}';
}
