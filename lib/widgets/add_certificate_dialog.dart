import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';

class AddCertificateDialog extends StatefulWidget {
  const AddCertificateDialog({super.key});

  @override
  State<AddCertificateDialog> createState() => _AddCertificateDialogState();
}

class _AddCertificateDialogState extends State<AddCertificateDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _institutionController = TextEditingController();
  final _yearController = TextEditingController();
  final _urlController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Certificate'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _institutionController,
              decoration: const InputDecoration(labelText: 'Institution'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter an institution';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _yearController,
              decoration: const InputDecoration(labelText: 'Year'),
            ),
            TextFormField(
              controller: _urlController,
              decoration: const InputDecoration(labelText: 'URL'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a URL';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final certificate = Certificate(
                name: _nameController.text,
                institution: _institutionController.text,
                year: _yearController.text,
                url: _urlController.text,
              );
              Navigator.of(context).pop(certificate);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}