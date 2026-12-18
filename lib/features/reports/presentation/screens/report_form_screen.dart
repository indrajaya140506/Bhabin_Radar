
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/services/image_picker_service.dart';
import '../../../../core/services/location_service.dart';
import '../providers/report_provider.dart';
import '../validators/report_form_validator.dart';
import 'report_review_screen.dart';

class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({super.key});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  int _lastDraftRevision = 0;

  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _background = Color(0xFFFAF8F9);
  static const Color _textSecondary = Color(0xFF8A8588);

  @override
  void initState() {
    super.initState();
    final provider = context.read<ReportProvider>();
    _lastDraftRevision = provider.draftRevision;
    _titleController = TextEditingController(text: provider.title);
    _descriptionController =
        TextEditingController(text: provider.description);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<bool> _explainPermission({
    required String title,
    required String message,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _pickPhoto(PhotoSource source) async {
    final isCamera = source == PhotoSource.camera;
    final confirmed = await _explainPermission(
      title: isCamera ? 'Izin kamera' : 'Akses foto',
      message: isCamera
          ? 'Kamera digunakan untuk mengambil foto bukti laporan.'
          : 'Galeri digunakan untuk memilih foto bukti laporan.',
    );
    if (confirmed && mounted) {
      await context.read<ReportProvider>().pickPhoto(source);
    }
  }

  Future<void> _getLocation() async {
    final confirmed = await _explainPermission(
      title: 'Izin lokasi',
      message:
          'Lokasi GPS diperlukan agar petugas dapat menindaklanjuti laporan '
          'di tempat kejadian.',
    );
    if (confirmed && mounted) {
      await context.read<ReportProvider>().acquireLocation();
    }
  }

  void _continueToReview() {
    final provider = context.read<ReportProvider>();
    provider.clearSubmittedReport();
    if (provider.validateDraft().isNotEmpty) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChangeNotifierProvider<ReportProvider>.value(
          value: provider,
          child: const ReportReviewScreen(),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? helper,
    String? error,
    bool alignLabelWithHint = false,
  }) {
    return InputDecoration(
      labelText: label,
      helperText: helper,
      errorText: error,
      alignLabelWithHint: alignLabelWithHint,
      prefixIcon: Icon(icon, color: _burgundy.withOpacity(0.7), size: 21),
      filled: true,
      fillColor: const Color(0xFFFAFAFB),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFFEAE7E9)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xFFEAE7E9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _burgundy, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.4),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEFECEF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
                  color: _burgundy.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: _burgundy, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'SF Pro Display',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF292529),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: 'SF Pro Display',
                        fontSize: 12,
                        color: _textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReportProvider>();

    if (_lastDraftRevision != provider.draftRevision) {
      _lastDraftRevision = provider.draftRevision;
      _titleController.text = provider.title;
      _descriptionController.text = provider.description;
    }

    final errors = provider.validationErrors;

    return Scaffold(
      key: const ValueKey('report-form-screen'),
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Buat Laporan',
          style: TextStyle(
            fontFamily: 'SF Pro Display',
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: _burgundy,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _burgundy,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Ceritakan kejadian dengan jelas. Foto dan lokasi '
                      'diperlukan sebelum laporan dapat ditinjau.',
                      style: TextStyle(
                        fontFamily: 'SF Pro Display',
                        fontSize: 13,
                        height: 1.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _sectionCard(
              title: 'Informasi Laporan',
              subtitle: 'Lengkapi informasi mengenai kejadian.',
              icon: Icons.description_outlined,
              child: Column(
                children: [
                  TextField(
                    key: const ValueKey('report-title-field'),
                    controller: _titleController,
                    maxLength: 100,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _inputDecoration(
                      label: 'Judul laporan',
                      icon: Icons.edit_note_rounded,
                      helper: '5–100 karakter',
                      error: errors[ReportFormValidator.titleField],
                    ),
                    onChanged: provider.updateTitle,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    key: const ValueKey('report-category-field'),
                    initialValue: provider.category,
                    decoration: _inputDecoration(
                      label: 'Kategori laporan',
                      icon: Icons.category_outlined,
                      error: errors[ReportFormValidator.categoryField],
                    ),
                    items: [
                      for (final category in ReportFormValidator.categories)
                        DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                    ],
                    onChanged: provider.updateCategory,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: const ValueKey('report-description-field'),
                    controller: _descriptionController,
                    minLines: 5,
                    maxLines: 8,
                    maxLength: 1000,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _inputDecoration(
                      label: 'Kronologi kejadian',
                      icon: Icons.article_outlined,
                      helper: '20–1.000 karakter',
                      error: errors[ReportFormValidator.descriptionField],
                      alignLabelWithHint: true,
                    ),
                    onChanged: provider.updateDescription,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _PhotoSection(
              photos: provider.photos,
              errorMessage: errors[ReportFormValidator.photosField],
              isLoading: provider.isLoading,
              onPickCamera: () => _pickPhoto(PhotoSource.camera),
              onPickGallery: () => _pickPhoto(PhotoSource.gallery),
              onRemove: provider.removePhoto,
            ),

            const SizedBox(height: 16),

            _LocationSection(
              coordinates: provider.coordinates,
              errorMessage: errors[ReportFormValidator.coordinatesField],
              isLoading: provider.isLoading,
              onGetLocation: _getLocation,
            ),

            if (provider.errorMessage != null &&
                provider.validationErrors.isEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  provider.errorMessage!,
                  key: const ValueKey('report-form-error'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 13,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            SizedBox(
              height: 52,
              child: FilledButton(
                key: const ValueKey('report-form-review-button'),
                onPressed:
                    provider.isLoading ? null : _continueToReview,
                style: FilledButton.styleFrom(
                  backgroundColor: _burgundy,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: _burgundy.withOpacity(0.4),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Lanjutkan ke Tinjau Laporan',
                      style: TextStyle(
                        fontFamily: 'SF Pro Display',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 9),
                    Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoSection extends StatelessWidget {
  const _PhotoSection({
    required this.photos,
    required this.errorMessage,
    required this.isLoading,
    required this.onPickCamera,
    required this.onPickGallery,
    required this.onRemove,
  });

  final List<PickedPhoto> photos;
  final String? errorMessage;
  final bool isLoading;
  final VoidCallback onPickCamera;
  final VoidCallback onPickGallery;
  final ValueChanged<PickedPhoto> onRemove;

  static const Color _burgundy = Color(0xFF650D2D);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEFECEF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
                  color: _burgundy.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.photo_camera_outlined,
                  color: _burgundy,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Foto Laporan',
                      style: TextStyle(
                        fontFamily: 'SF Pro Display',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      '1–5 foto, maksimal 5 MB per foto',
                      style: TextStyle(
                        fontFamily: 'SF Pro Display',
                        fontSize: 12,
                        color: Color(0xFF8A8588),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('report-photo-camera'),
                  onPressed: isLoading ? null : onPickCamera,
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('Kamera'),
                  style: _buttonStyle(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('report-photo-gallery'),
                  onPressed: isLoading ? null : onPickGallery,
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Galeri'),
                  style: _buttonStyle(),
                ),
              ),
            ],
          ),
          if (isLoading) ...[
            const SizedBox(height: 14),
            const LinearProgressIndicator(
              color: _burgundy,
              backgroundColor: Color(0xFFF0E8EB),
            ),
          ],
          for (final photo in photos) ...[
            const SizedBox(height: 10),
            Container(
              key: ValueKey('report-photo-${photo.path}'),
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEAE7E9)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _buildPhotoThumbnail(photo),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          photo.path.replaceAll('\\', '/').split('/').last,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${(photo.sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF8A8588),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: ValueKey('report-photo-remove-${photo.path}'),
                    tooltip: 'Hapus foto',
                    onPressed: isLoading ? null : () => onRemove(photo),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              errorMessage!,
              key: const ValueKey('report-photos-error'),
              style: TextStyle(color: colorScheme.error, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  ButtonStyle _buttonStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: _burgundy,
      side: BorderSide(color: _burgundy.withOpacity(0.25)),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
      ),
      textStyle: const TextStyle(
        fontFamily: 'SF Pro Display',
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildPhotoThumbnail(PickedPhoto photo) {
    Widget fallback(_, _, _) => const SizedBox(
          width: 48,
          height: 48,
          child: Icon(Icons.image_outlined),
        );

    if (photo.bytes != null) {
      return Image.memory(
        photo.bytes!,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: fallback,
      );
    }

    if (kIsWeb) {
      return Image.network(
        photo.path,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: fallback,
      );
    }

    return Image.file(
      File(photo.path),
      width: 48,
      height: 48,
      fit: BoxFit.cover,
      errorBuilder: fallback,
    );
  }
}

class _LocationSection extends StatelessWidget {
  const _LocationSection({
    required this.coordinates,
    required this.errorMessage,
    required this.isLoading,
    required this.onGetLocation,
  });

  final Coordinates? coordinates;
  final String? errorMessage;
  final bool isLoading;
  final VoidCallback onGetLocation;

  static const Color _burgundy = Color(0xFF650D2D);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final location = coordinates;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEFECEF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
                  color: _burgundy.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: _burgundy,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lokasi Kejadian',
                      style: TextStyle(
                        fontFamily: 'SF Pro Display',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Tentukan lokasi melalui GPS perangkat.',
                      style: TextStyle(
                        fontFamily: 'SF Pro Display',
                        fontSize: 12,
                        color: Color(0xFF8A8588),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEAE7E9)),
            ),
            child: Row(
              children: [
                Icon(
                  location == null
                      ? Icons.location_searching_rounded
                      : Icons.check_circle_outline_rounded,
                  color: location == null ? Colors.grey : Colors.green,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    location == null
                        ? 'Lokasi GPS belum diambil.'
                        : '${location.latitude.toStringAsFixed(6)}, '
                            '${location.longitude.toStringAsFixed(6)}',
                    key: location == null
                        ? null
                        : const ValueKey('report-coordinates'),
                    style: const TextStyle(
                      fontFamily: 'SF Pro Display',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const ValueKey('report-location-button'),
              onPressed: isLoading ? null : onGetLocation,
              icon: const Icon(Icons.my_location_rounded, size: 18),
              label: const Text('Ambil Lokasi GPS'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _burgundy,
                side: BorderSide(color: _burgundy.withOpacity(0.25)),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
                textStyle: const TextStyle(
                  fontFamily: 'SF Pro Display',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              errorMessage!,
              key: const ValueKey('report-coordinates-error'),
              style: TextStyle(
                color: colorScheme.error,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
