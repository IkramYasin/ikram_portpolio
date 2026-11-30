import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';

class TrainingDialog extends StatefulWidget {
  final Training? training;

  const TrainingDialog({super.key, this.training});

  @override
  State<TrainingDialog> createState() => _TrainingDialogState();
}

class _TrainingDialogState extends State<TrainingDialog> {
  late TextEditingController _nameController;
  late TextEditingController _institutionController;
  late TextEditingController _yearController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.training?.name ?? '');
    _institutionController = TextEditingController(text: widget.training?.institution ?? '');
    _yearController = TextEditingController(text: widget.training?.year ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.training == null ? 'Add Training' : 'Edit Training'),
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
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final training = Training(
              name: _nameController.text,
              institution: _institutionController.text,
              year: _yearController.text,
            );
            Navigator.of(context).pop(training);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}