import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/report_follow_up_provider.dart';

class ReportFollowUpScreen extends StatefulWidget {
  const ReportFollowUpScreen({
    super.key,
    required this.reportId,
    required this.reportNumber,
    required this.currentStatus,
  });

  final String reportId;
  final String reportNumber;
  final String currentStatus;

  @override
  State<ReportFollowUpScreen> createState() => _ReportFollowUpScreenState();
}

class _ReportFollowUpScreenState extends State<ReportFollowUpScreen> {
  static const Color _burgundy = Color(0xFF650D2D);
  static const Color _darkBurgundy = Color(0xFF43091F);
  static const Color _background = Color(0xFFFAF8F9);
  static const Color _textDark = Color(0xFF292329);
  static const Color _textGrey = Color(0xFF817980);
  static const Color _border = Color(0xFFECE6E9);

  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  late String _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.currentStatus;
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReportFollowUpProvider>();
    final maxNotesLength = _selectedStatus == 'Ditolak' ? 500 : 1000;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: _textDark,
            size: 20,
          ),
        ),
        title: const Text(
          'Tindak Lanjut',
          style: TextStyle(
            color: _textDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              // Header
              const Text(
                'Perbarui Laporan',
                style: TextStyle(
                  color: _darkBurgundy,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Berikan perkembangan atau keputusan terhadap laporan masyarakat.',
                style: TextStyle(
                  color: _textGrey,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 24),

              // Report Information
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: _burgundy.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.description_outlined,
                        color: _burgundy,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nomor Laporan',
                            style: TextStyle(
                              color: _textGrey,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            widget.reportNumber,
                            style: const TextStyle(
                              color: _textDark,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Status Section
              _buildSectionTitle(
                'Status Laporan',
                'Pilih status terbaru dari laporan ini.',
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                key: const ValueKey('follow-up-status'),
                initialValue: _selectedStatus,
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(
                    Icons.flag_outlined,
                    color: _burgundy,
                    size: 21,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 17,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: _burgundy,
                      width: 1.5,
                    ),
                  ),
                ),
                items: [
                  for (final status in reportFollowUpStatuses)
                    DropdownMenuItem(
                      value: status,
                      child: Text(
                        status,
                        style: const TextStyle(
                          color: _textDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
                onChanged: provider.isSubmitting
                    ? null
                    : (status) {
                        if (status == null) {
                          return;
                        }
                        setState(() => _selectedStatus = status);
                      },
              ),

              const SizedBox(height: 24),

              // Notes Section
              _buildSectionTitle(
                _selectedStatus == 'Ditolak'
                    ? 'Alasan Penolakan'
                    : 'Catatan Tindak Lanjut',
                _selectedStatus == 'Ditolak'
                    ? 'Jelaskan alasan laporan tidak dapat diproses.'
                    : 'Tuliskan informasi perkembangan penanganan laporan.',
              ),
              const SizedBox(height: 12),

              TextFormField(
                key: const ValueKey('follow-up-notes'),
                controller: _notesController,
                enabled: !provider.isSubmitting,
                maxLines: 6,
                maxLength: maxNotesLength,
                style: const TextStyle(
                  color: _textDark,
                  fontSize: 14,
                  height: 1.5,
                ),
                decoration: InputDecoration(
                  hintText: _selectedStatus == 'Ditolak'
                      ? 'Masukkan alasan penolakan laporan...'
                      : 'Tuliskan catatan tindak lanjut...',
                  hintStyle: const TextStyle(
                    color: Color(0xFFB0A8AD),
                    fontSize: 13,
                  ),
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(16),
                  counterStyle: const TextStyle(
                    color: _textGrey,
                    fontSize: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: _burgundy,
                      width: 1.5,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Colors.redAccent),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Colors.redAccent,
                      width: 1.5,
                    ),
                  ),
                ),
                validator: (value) {
                  final notes = value?.trim() ?? '';

                  if (_selectedStatus == 'Ditolak' && notes.isEmpty) {
                    return 'Alasan penolakan wajib diisi.';
                  }

                  if (notes.runes.length > maxNotesLength) {
                    return 'Maksimal $maxNotesLength karakter.';
                  }

                  return null;
                },
              ),

              // Error Message
              if (provider.errorMessage case final message?) ...[
                const SizedBox(height: 14),
                Container(
                  key: const ValueKey('follow-up-error'),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFFFD6D6),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          message,
                          style: const TextStyle(
                            color: Color(0xFFB3261E),
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 28),

              // Submit Button
              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  key: const ValueKey('follow-up-submit'),
                  onPressed: provider.isSubmitting ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _burgundy,
                    disabledBackgroundColor: _burgundy.withOpacity(0.5),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: provider.isSubmitting
                      ? const SizedBox.square(
                          dimension: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.save_outlined,
                          size: 20,
                        ),
                  label: Text(
                    provider.isSubmitting
                        ? 'Menyimpan...'
                        : 'Simpan Tindak Lanjut',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              const Center(
                child: Text(
                  'Pastikan informasi yang diberikan sudah benar.',
                  style: TextStyle(
                    color: _textGrey,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _textDark,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: _textGrey,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final saved = await context.read<ReportFollowUpProvider>().submit(
      reportId: widget.reportId,
      status: _selectedStatus,
      notes: _notesController.text,
    );

    if (!mounted || !saved) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tindak lanjut tersimpan.'),
      ),
    );

    Navigator.of(context).pop(true);
  }
}