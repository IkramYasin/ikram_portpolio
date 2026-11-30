import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';

class AddTrainingDialog extends StatefulWidget {
  const AddTrainingDialog({super.key});

  @override
  State<AddTrainingDialog> createState() => _AddTrainingDialogState();
}

class _AddTrainingDialogState extends State<AddTrainingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _institutionController = TextEditingController();
  final _yearController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Training'),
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
              final training = Training(
                name: _nameController.text,
                institution: _institutionController.text,
                year: _yearController.text,
              );
              Navigator.of(context).pop(training);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}