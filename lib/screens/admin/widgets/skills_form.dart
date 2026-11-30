import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/screens/admin/widgets/skill_dialog.dart';

class SkillsForm extends StatefulWidget {
  final List<Skill> skills;
  final ValueChanged<List<Skill>> onChanged;

  const SkillsForm({super.key, required this.skills, required this.onChanged});

  @override
  State<SkillsForm> createState() => _SkillsFormState();
}

class _SkillsFormState extends State<SkillsForm> {
  void _addSkill() async {
    final newSkill = await showDialog<Skill>(
      context: context,
      builder: (context) => const SkillDialog(),
    );
    if (newSkill != null) {
      final updatedSkills = [...widget.skills, newSkill];
      widget.onChanged(updatedSkills);
    }
  }

  void _editSkill(int index) async {
    final updatedSkill = await showDialog<Skill>(
      context: context,
      builder: (context) => SkillDialog(skill: widget.skills[index]),
    );
    if (updatedSkill != null) {
      final updatedSkills = [...widget.skills];
      updatedSkills[index] = updatedSkill;
      widget.onChanged(updatedSkills);
    }
  }

  void _removeSkill(int index) {
    final updatedSkills = [...widget.skills];
    updatedSkills.removeAt(index);
    widget.onChanged(updatedSkills);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
      Expanded(
        child: ListView.builder(
          itemCount: widget.skills.length,
          itemBuilder: (context, index) {
            final skill = widget.skills[index];
            return ListTile(
              title: Text(skill.name),
              subtitle: LinearProgressIndicator(value: skill.level),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _editSkill(index),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _removeSkill(index),
                  ),
                ],
              ),
            );
          },
        ),
      ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _addSkill,
          child: const Text('Add Skill'),
        ),
      ],
    );
  }
}