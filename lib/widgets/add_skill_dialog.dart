import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';

class AddSkillDialog extends StatefulWidget {
  const AddSkillDialog({super.key});

  @override
  State<AddSkillDialog> createState() => _AddSkillDialogState();
}

class _AddSkillDialogState extends State<AddSkillDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  double _level = 0.5;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Skill'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Skill Name'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a skill name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Proficiency Level'),
                Expanded(
                  child: Slider(
                    value: _level,
                    onChanged: (value) => setState(() => _level = value),
                    min: 0,
                    max: 1,
                    divisions: 10,
                    label: '${(_level * 100).toInt()}%',
                  ),
                ),
              ],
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
              final skill = Skill(
                name: _nameController.text,
                level: _level,
              );
              Navigator.of(context).pop(skill);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}