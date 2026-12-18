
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
  State<UserReportDetailScreen> createState() =>
      _UserReportDetailScreenState();
}

class _UserReportDetailScreenState extends State<UserReportDetailScreen> {
  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _background = Color(0xFFFAF8F9);
  static const Color _text = Color(0xFF292529);
  static const Color _secondary = Color(0xFF898389);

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
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Detail Laporan',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: _burgundy,
          ),
        ),
        actions: [
          IconButton(
            key: const ValueKey('report-detail-refresh'),
            tooltip: 'Muat ulang detail',
            onPressed: provider.isLoadingDetail
                ? null
                : () => provider.loadReportDetail(widget.reportId),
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
    if (provider.isLoadingDetail) {
      return const Center(
        child: CircularProgressIndicator(
          key: ValueKey('report-detail-loading'),
          color: _burgundy,
          strokeWidth: 2.5,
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
              const _StateIcon(icon: Icons.error_outline_rounded),
              const SizedBox(height: 16),
              const Text(
                'Gagal Memuat Detail',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: _text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                provider.detailErrorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                key: const ValueKey('report-detail-retry'),
                onPressed: () => provider.loadReportDetail(widget.reportId),
                style: _buttonStyle(),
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
          style: TextStyle(
            color: _secondary,
            fontSize: 13,
          ),
        ),
      );
    }

    return ListView(
      key: const ValueKey('report-detail-content'),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        _buildReportHeader(detail),
        const SizedBox(height: 15),
        _buildDescriptionCard(detail.description),
        const SizedBox(height: 15),
        _buildLocationCard(detail),
        const SizedBox(height: 15),
        _buildPhotoCard(provider),
        const SizedBox(height: 22),
        _buildFollowUpSection(detail, provider),
      ],
    );
  }

  Widget _buildReportHeader(dynamic detail) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: _burgundy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  detail.reportNumber,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _StatusBadge(status: detail.status),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            detail.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.13),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.category_outlined,
                  color: Colors.white,
                  size: 15,
                ),
                const SizedBox(width: 7),
                Text(
                  detail.category,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          Divider(
            height: 1,
            color: Colors.white.withOpacity(0.2),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: Colors.white.withOpacity(0.8),
                size: 14,
              ),
              const SizedBox(width: 8),
              Text(
                'Dikirim: ${_formatDateWita(detail.createdAt)}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(String description) {
    return _DetailCard(
      title: 'Kronologi Kejadian',
      icon: Icons.article_outlined,
      child: Text(
        description,
        style: const TextStyle(
          color: Color(0xFF454047),
          fontSize: 13,
          height: 1.7,
        ),
      ),
    );
  }

  Widget _buildLocationCard(dynamic detail) {
    return _DetailCard(
      title: 'Lokasi Kejadian',
      icon: Icons.location_on_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (detail.locationName != null &&
              detail.locationName!.isNotEmpty) ...[
            Text(
              detail.locationName!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _text,
              ),
            ),
            const SizedBox(height: 12),
          ],
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: _background,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: const Color(0xFFEFECEF),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.my_location_outlined,
                  color: _burgundy,
                  size: 19,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Koordinat GPS',
                        style: TextStyle(
                          fontSize: 11,
                          color: _secondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${detail.latitude.toStringAsFixed(6)}, '
                        '${detail.longitude.toStringAsFixed(6)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _text,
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

  Widget _buildPhotoCard(UserReportProvider provider) {
    return _DetailCard(
      title: 'Foto Dokumentasi',
      icon: Icons.photo_library_outlined,
      child: _PrivateMediaView(
        signedUrl: provider.signedReportPhotoUrl,
        errorMessage: provider.reportPhotoErrorMessage,
        emptyLabel: 'Foto laporan tidak tersedia.',
        errorKey: const ValueKey('report-detail-photo-error'),
        imageKey: const ValueKey('report-detail-photo'),
      ),
    );
  }

  Widget _buildFollowUpSection(dynamic detail, UserReportProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Riwayat Tindak Lanjut',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _text,
                ),
              ),
            ),
            Text(
              '${detail.followUps.length} Aktivitas',
              style: const TextStyle(
                fontSize: 11,
                color: _secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Perkembangan penanganan laporan oleh petugas.',
          style: TextStyle(
            fontSize: 12,
            color: _secondary,
          ),
        ),
        const SizedBox(height: 14),
        if (detail.followUps.isEmpty)
          Container(
            key: const ValueKey('report-detail-followups-empty'),
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: const Color(0xFFEFECEF),
              ),
            ),
            child: const Column(
              children: [
                _StateIcon(icon: Icons.history_rounded),
                SizedBox(height: 12),
                Text(
                  'Belum Ada Tindak Lanjut',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _text,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Belum ada catatan tindak lanjut dari petugas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: _secondary,
                  ),
                ),
              ],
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

  ButtonStyle _buttonStyle() {
    return FilledButton.styleFrom(
      backgroundColor: _burgundy,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 13,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFEFECEF),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFF650D2D).withOpacity(0.07),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF650D2D),
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF292529),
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
    return Container(
      key: ValueKey('report-followup-${followUp.id}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFEFECEF),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  followUp.status,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF650D2D),
                  ),
                ),
              ),
              Text(
                _formatDateWita(followUp.createdAt),
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF898389),
                ),
              ),
            ],
          ),
          if (followUp.notes != null &&
              followUp.notes!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(
              height: 1,
              color: Color(0xFFF0EDEF),
            ),
            const SizedBox(height: 12),
            Text(
              followUp.notes!,
              style: const TextStyle(
                fontSize: 13,
                height: 1.6,
                color: Color(0xFF454047),
              ),
            ),
          ],
          if (followUp.evidenceUrl != null &&
              followUp.evidenceUrl!.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Foto Tindak Lanjut',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF292529),
              ),
            ),
            const SizedBox(height: 9),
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
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          error,
          key: errorKey,
          style: TextStyle(
            color: Theme.of(context).colorScheme.error,
            fontSize: 12,
          ),
        ),
      );
    }

    if (signedUrl == null || signedUrl!.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF8F9),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          emptyLabel,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF898389),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: Image.network(
        signedUrl!,
        key: imageKey,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          height: 100,
          width: double.infinity,
          alignment: Alignment.center,
          color: const Color(0xFFFAF8F9),
          child: Text(
            'Gagal menampilkan foto privat.',
            key: errorKey,
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _StateIcon extends StatelessWidget {
  const _StateIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: const Color(0xFF650D2D).withOpacity(0.07),
        borderRadius: BorderRadius.circular(19),
      ),
      child: Icon(
        icon,
        size: 30,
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
