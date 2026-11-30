import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';

class SkillDialog extends StatefulWidget {
  final Skill? skill;

  const SkillDialog({super.key, this.skill});

  @override
  State<SkillDialog> createState() => _SkillDialogState();
}

class _SkillDialogState extends State<SkillDialog> {
  late TextEditingController _nameController;
  late double _level;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.skill?.name ?? '');
    _level = widget.skill?.level ?? 0.5;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.skill == null ? 'Add Skill' : 'Edit Skill'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          Slider(
            value: _level,
            onChanged: (value) {
              setState(() {
                _level = value;
              });
            },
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
            final skill = Skill(
              name: _nameController.text,
              level: _level,
            );
            Navigator.of(context).pop(skill);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}