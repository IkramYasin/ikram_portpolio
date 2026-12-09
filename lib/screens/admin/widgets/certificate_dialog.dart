import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';

class CertificateDialog extends StatefulWidget {
  final Certificate? certificate;

  const CertificateDialog({super.key, this.certificate});

  @override
  State<CertificateDialog> createState() => _CertificateDialogState();
}

class _CertificateDialogState extends State<CertificateDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _institutionController;
  late final TextEditingController _yearController;
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.certificate?.name ?? '');
    _institutionController =
        TextEditingController(text: widget.certificate?.institution ?? '');
    _yearController =
        TextEditingController(text: widget.certificate?.year ?? '');
    _urlController = TextEditingController(text: widget.certificate?.url ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _institutionController.dispose();
    _yearController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.certificate == null ? 'Add Certificate' : 'Edit Certificate',
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Certificate Title',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Title is required'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _institutionController,
                  decoration: const InputDecoration(
                    labelText: 'Issuing Organization',
                    hintText: 'e.g. IBM, Google, Coursera',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Issuer is required'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _yearController,
                  decoration: const InputDecoration(
                    labelText: 'Year (optional)',
                    hintText: 'e.g. 2024',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _urlController,
                  decoration: const InputDecoration(
                    labelText: 'Verification URL (optional)',
                    hintText: 'https://www.coursera.org/...',
                  ),
                  validator: (v) {
                    final trimmed = v?.trim() ?? '';
                    if (trimmed.isEmpty) return null;
                    final uri = Uri.tryParse(trimmed);
                    if (uri == null ||
                        (uri.scheme != 'http' && uri.scheme != 'https')) {
                      return 'Enter a valid http/https URL';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final yr = _yearController.text.trim();
            Navigator.of(context).pop(
              Certificate(
                name: _nameController.text.trim(),
                institution: _institutionController.text.trim(),
                year: yr.isEmpty ? null : yr,
                url: _urlController.text.trim(),
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
