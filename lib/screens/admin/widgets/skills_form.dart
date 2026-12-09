import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/screens/admin/widgets/skill_dialog.dart';
import 'package:ikram_portpolio/theme/app_theme.dart';
import 'package:ikram_portpolio/widgets/common.dart';

class SkillsForm extends StatefulWidget {
  final List<Skill> skills;
  final ValueChanged<List<Skill>> onChanged;

  const SkillsForm({super.key, required this.skills, required this.onChanged});

  @override
  State<SkillsForm> createState() => _SkillsFormState();
}

class _SkillsFormState extends State<SkillsForm> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addSkill() async {
    final newSkill = await showDialog<Skill>(
      context: context,
      builder: (context) => const SkillDialog(),
    );
    if (newSkill != null) {
      widget.onChanged([...widget.skills, newSkill]);
    }
  }

  Future<void> _editSkill(int index) async {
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
    final filteredEntries = <MapEntry<int, Skill>>[
      for (var i = 0; i < widget.skills.length; i++)
        if (_query.isEmpty ||
            widget.skills[i].name.toLowerCase().contains(_query.toLowerCase()))
          MapEntry(i, widget.skills[i]),
    ];

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 280,
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'Filter skills...',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close, size: 16),
                          )
                        : null,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _addSkill,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Skill'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: filteredEntries.isEmpty
                ? EmptyStateCard(
                    icon: Icons.code,
                    title: widget.skills.isEmpty
                        ? 'No skills added yet'
                        : 'No matching skills',
                    subtitle: widget.skills.isEmpty
                        ? 'Add your programming languages, frameworks, and tools.'
                        : 'Try clearing the search filter.',
                    actionLabel:
                        widget.skills.isEmpty ? 'Add First Skill' : 'Clear Filter',
                    onAction: widget.skills.isEmpty
                        ? _addSkill
                        : () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                  )
                : ListView.separated(
                    itemCount: filteredEntries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final entry = filteredEntries[idx];
                      final skill = entry.value;
                      final level = skill.level.clamp(0.0, 1.0);

                      return Panel(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        skill.name,
                                        style: AppText.body(
                                          size: 14,
                                          weight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${(level * 100).round()}%',
                                        style: AppText.mono(
                                          size: 11.5,
                                          color: AppColors.cyan,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: level,
                                      backgroundColor: AppColors.bg,
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        AppColors.cyan,
                                      ),
                                      minHeight: 5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              tooltip: 'Edit skill',
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              onPressed: () => _editSkill(entry.key),
                            ),
                            IconButton(
                              tooltip: 'Remove skill',
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: AppColors.danger,
                              ),
                              onPressed: () => _removeSkill(entry.key),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
