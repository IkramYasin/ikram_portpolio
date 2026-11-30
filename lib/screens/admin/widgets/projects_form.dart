import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/screens/admin/widgets/project_dialog.dart';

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
  void _addProject() async {
    final newProject = await showDialog<Project>(
      context: context,
      builder: (context) => const ProjectDialog(),
    );
    if (newProject != null) {
      final updatedProjects = [...widget.projects, newProject];
      widget.onProjectsChanged(updatedProjects);
    }
  }

  void _editProject(int index) async {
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
    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          itemCount: widget.projects.length,
          itemBuilder: (context, index) {
            final project = widget.projects[index];
            return ListTile(
              title: Text(project.name),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _editProject(index),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _removeProject(index),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _addProject,
          child: const Text('Add Project'),
        ),
      ],
    );
  }
}