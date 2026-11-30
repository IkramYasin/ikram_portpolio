import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';

class CertificateDialog extends StatefulWidget {
  final Certificate? certificate;

  const CertificateDialog({super.key, this.certificate});

  @override
  State<CertificateDialog> createState() => _CertificateDialogState();
}

class _CertificateDialogState extends State<CertificateDialog> {
  late TextEditingController _nameController;
  late TextEditingController _institutionController;
  late TextEditingController _yearController;
  late TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.certificate?.name ?? '');
    _institutionController = TextEditingController(text: widget.certificate?.institution ?? '');
    _yearController = TextEditingController(text: widget.certificate?.year ?? '');
    _urlController = TextEditingController(text: widget.certificate?.url ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.certificate == null ? 'Add Certificate' : 'Edit Certificate'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          TextField(
            controller: _institutionController,
            decoration: const InputDecoration(labelText: 'Institution'),
          ),
          TextField(
            controller: _yearController,
            decoration: const InputDecoration(labelText: 'Year'),
          ),
          TextField(
            controller: _urlController,
            decoration: const InputDecoration(labelText: 'URL'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final certificate = Certificate(
              name: _nameController.text,
              institution: _institutionController.text,
              year: _yearController.text,
              url: _urlController.text,
            );
            Navigator.of(context).pop(certificate);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}