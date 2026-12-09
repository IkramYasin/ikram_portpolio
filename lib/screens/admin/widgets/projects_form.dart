import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/screens/admin/widgets/project_dialog.dart';
import 'package:ikram_portpolio/theme/app_theme.dart';
import 'package:ikram_portpolio/widgets/common.dart';

class ProjectsForm extends StatefulWidget {
  final List<Project> projects;
  final ValueChanged<List<Project>> onProjectsChanged;

  const ProjectsForm({
    super.key,
    required this.projects,
    required this.onProjectsChanged,
  });

  @override
  State<ProjectsForm> createState() => _ProjectsFormState();
}

class _ProjectsFormState extends State<ProjectsForm> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addProject() async {
    final newProject = await showDialog<Project>(
      context: context,
      builder: (context) => const ProjectDialog(),
    );
    if (newProject != null) {
      widget.onProjectsChanged([...widget.projects, newProject]);
    }
  }

  Future<void> _editProject(int index) async {
    final updatedProject = await showDialog<Project>(
      context: context,
      builder: (context) => ProjectDialog(project: widget.projects[index]),
    );
    if (updatedProject != null) {
      final updatedProjects = [...widget.projects];
      updatedProjects[index] = updatedProject;
      widget.onProjectsChanged(updatedProjects);
    }
  }

  void _removeProject(int index) {
    final updatedProjects = [...widget.projects];
    updatedProjects.removeAt(index);
    widget.onProjectsChanged(updatedProjects);
  }

  @override
  Widget build(BuildContext context) {
    final filteredEntries = <MapEntry<int, Project>>[
      for (var i = 0; i < widget.projects.length; i++)
        if (_query.isEmpty ||
            widget.projects[i].name.toLowerCase().contains(_query.toLowerCase()) ||
            widget.projects[i].tags.any(
              (t) => t.toLowerCase().contains(_query.toLowerCase()),
            ))
          MapEntry(i, widget.projects[i]),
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
                    hintText: 'Filter projects or tags...',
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
                onPressed: _addProject,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Project'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: filteredEntries.isEmpty
                ? EmptyStateCard(
                    icon: Icons.folder_open_outlined,
                    title: widget.projects.isEmpty
                        ? 'No projects added yet'
                        : 'No matching projects',
                    subtitle: widget.projects.isEmpty
                        ? 'Showcase your web, mobile, or AI projects here.'
                        : 'Try clearing the search filter.',
                    actionLabel: widget.projects.isEmpty
                        ? 'Add First Project'
                        : 'Clear Filter',
                    onAction: widget.projects.isEmpty
                        ? _addProject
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
                      final project = entry.value;

                      return Panel(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    project.name,
                                    style: AppText.display(
                                      size: 16,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    project.description,
                                    style: AppText.body(
                                      size: 13,
                                      color: AppColors.muted,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (project.tags.isNotEmpty ||
                                      project.url.trim().isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        for (final tag in project.tags)
                                          TagChip(tag),
                                        if (project.url.trim().isNotEmpty)
                                          const TagChip('Has URL'),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              tooltip: 'Edit project',
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              onPressed: () => _editProject(entry.key),
                            ),
                            IconButton(
                              tooltip: 'Remove project',
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: AppColors.danger,
                              ),
                              onPressed: () => _removeProject(entry.key),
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
