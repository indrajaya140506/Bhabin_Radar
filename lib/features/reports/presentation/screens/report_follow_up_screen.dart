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
      appBar: AppBar(title: const Text('Tindak Lanjut Laporan')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                widget.reportNumber,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: const ValueKey('follow-up-status'),
                initialValue: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status laporan',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final status in reportFollowUpStatuses)
                    DropdownMenuItem(value: status, child: Text(status)),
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
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('follow-up-notes'),
                controller: _notesController,
                enabled: !provider.isSubmitting,
                maxLines: 5,
                maxLength: maxNotesLength,
                decoration: InputDecoration(
                  labelText: _selectedStatus == 'Ditolak'
                      ? 'Alasan penolakan'
                      : 'Catatan tindak lanjut',
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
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
              if (provider.errorMessage case final message?) ...[
                const SizedBox(height: 8),
                Text(
                  message,
                  key: const ValueKey('follow-up-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const ValueKey('follow-up-submit'),
                onPressed: provider.isSubmitting ? null : _submit,
                icon: provider.isSubmitting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  provider.isSubmitting
                      ? 'Menyimpan...'
                      : 'Simpan tindak lanjut',
                ),
              ),
            ],
          ),
        ),
      ),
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

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Tindak lanjut tersimpan.')));
    Navigator.of(context).pop(true);
  }
}
