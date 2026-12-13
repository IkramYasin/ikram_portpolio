import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';

class TrainingDialog extends StatefulWidget {
  final Training? training;

  const TrainingDialog({super.key, this.training});

  @override
  State<TrainingDialog> createState() => _TrainingDialogState();
}

class _TrainingDialogState extends State<TrainingDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _institutionController;
  late final TextEditingController _yearController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.training?.name ?? '');
    _institutionController = TextEditingController(
      text: widget.training?.institution ?? '',
    );
    _yearController = TextEditingController(text: widget.training?.year ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _institutionController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.training == null ? 'Add Education / Training' : 'Edit Entry',
      ),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Program or Course Name',
                  hintText: 'Program or course name',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _institutionController,
                decoration: const InputDecoration(
                  labelText: 'Institution',
                  hintText: 'Institution or organization',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Institution is required'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _yearController,
                decoration: const InputDecoration(
                  labelText: 'Year / Duration (optional)',
                  hintText: 'e.g. 2022 - Present',
                ),
              ),
            ],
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
              Training(
                name: _nameController.text.trim(),
                institution: _institutionController.text.trim(),
                year: yr.isEmpty ? null : yr,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
