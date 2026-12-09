import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/theme/app_theme.dart';

class SkillDialog extends StatefulWidget {
  final Skill? skill;

  const SkillDialog({super.key, this.skill});

  @override
  State<SkillDialog> createState() => _SkillDialogState();
}

class _SkillDialogState extends State<SkillDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late double _level;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.skill?.name ?? '');
    _level = (widget.skill?.level ?? 0.7).clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.skill == null ? 'Add Skill' : 'Edit Skill'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Skill Name',
                  hintText: 'e.g. Flutter, Python, FastAPI',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a skill name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Proficiency Level',
                    style: AppText.body(size: 13, color: AppColors.muted),
                  ),
                  Text(
                    '${(_level * 100).round()}%',
                    style: AppText.mono(size: 12, color: AppColors.cyan),
                  ),
                ],
              ),
              Slider(
                value: _level,
                min: 0.1,
                max: 1.0,
                divisions: 18,
                activeColor: AppColors.cyan,
                onChanged: (value) => setState(() => _level = value),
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
            Navigator.of(context).pop(
              Skill(
                name: _nameController.text.trim(),
                level: _level,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
