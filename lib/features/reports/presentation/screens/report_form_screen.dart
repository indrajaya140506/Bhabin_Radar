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

  @override
  void initState() {
    super.initState();
    final provider = context.read<ReportProvider>();
    _lastDraftRevision = provider.draftRevision;
    _titleController = TextEditingController(text: provider.title);
    _descriptionController = TextEditingController(text: provider.description);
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
      appBar: AppBar(title: const Text('Buat Laporan')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Ceritakan kejadian dengan jelas. Foto dan lokasi diperlukan '
              'sebelum laporan dapat ditinjau.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            TextField(
              key: const ValueKey('report-title-field'),
              controller: _titleController,
              maxLength: 100,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Judul laporan',
                helperText: '5–100 karakter',
                errorText: errors[ReportFormValidator.titleField],
                border: const OutlineInputBorder(),
              ),
              onChanged: provider.updateTitle,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const ValueKey('report-category-field'),
              initialValue: provider.category,
              decoration: InputDecoration(
                labelText: 'Kategori',
                errorText: errors[ReportFormValidator.categoryField],
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final category in ReportFormValidator.categories)
                  DropdownMenuItem(value: category, child: Text(category)),
              ],
              onChanged: provider.updateCategory,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('report-description-field'),
              controller: _descriptionController,
              minLines: 5,
              maxLines: 8,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Kronologi kejadian',
                helperText: '20–1.000 karakter',
                errorText: errors[ReportFormValidator.descriptionField],
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
              onChanged: provider.updateDescription,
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
              Text(
                provider.errorMessage!,
                key: const ValueKey('report-form-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('report-form-review-button'),
              onPressed: provider.isLoading ? null : _continueToReview,
              child: const Text('Lanjutkan ke Tinjau Laporan'),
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Foto laporan (1–5, maksimal 5 MB per foto)'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              key: const ValueKey('report-photo-camera'),
              onPressed: isLoading ? null : onPickCamera,
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Ambil foto'),
            ),
            OutlinedButton.icon(
              key: const ValueKey('report-photo-gallery'),
              onPressed: isLoading ? null : onPickGallery,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Pilih dari galeri'),
            ),
          ],
        ),
        if (isLoading) const LinearProgressIndicator(),
        for (final photo in photos)
          Card(
            key: ValueKey('report-photo-${photo.path}'),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: _buildPhotoThumbnail(photo),
              ),
              title: Text(
                photo.path.replaceAll('\\', '/').split('/').last,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${(photo.sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB',
              ),
              trailing: IconButton(
                key: ValueKey('report-photo-remove-${photo.path}'),
                tooltip: 'Hapus foto',
                onPressed: isLoading ? null : () => onRemove(photo),
                icon: const Icon(Icons.close),
              ),
            ),
          ),
        if (errorMessage != null)
          Text(
            errorMessage!,
            key: const ValueKey('report-photos-error'),
            style: TextStyle(color: colorScheme.error),
          ),
      ],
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final location = coordinates;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Lokasi kejadian'),
        const SizedBox(height: 8),
        if (location == null)
          const Text('Lokasi GPS belum diambil.')
        else
          Text(
            '${location.latitude.toStringAsFixed(6)}, '
            '${location.longitude.toStringAsFixed(6)}',
            key: const ValueKey('report-coordinates'),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('report-location-button'),
          onPressed: isLoading ? null : onGetLocation,
          icon: const Icon(Icons.my_location),
          label: const Text('Ambil Lokasi GPS'),
        ),
        if (errorMessage != null)
          Text(
            errorMessage!,
            key: const ValueKey('report-coordinates-error'),
            style: TextStyle(color: colorScheme.error),
          ),
      ],
    );
  }
}
