import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/services/portfolio_store.dart';
import 'package:ikram_portpolio/theme/app_theme.dart';
import 'package:ikram_portpolio/widgets/common.dart';

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  String _selectedFilter = 'All';
  static const _filters = ['All', 'Web', 'Mobile', 'AI / Security'];

  @override
  Widget build(BuildContext context) {
    final small = R.isSmall(context);
    return Consumer<PortfolioStore>(
      builder: (context, store, child) {
        final allProjects = store.portfolioData.projects;

        final projects = allProjects.where((p) {
          if (_selectedFilter == 'All') return true;
          final searchable =
              '${p.name} ${p.description} ${p.tags.join(' ')}'.toLowerCase();
          return switch (_selectedFilter) {
            'Web' => searchable.contains('web') ||
                searchable.contains('html') ||
                searchable.contains('javascript'),
            'Mobile' => searchable.contains('mobile') ||
                searchable.contains('flutter') ||
                searchable.contains('android'),
            'AI / Security' => searchable.contains('ai') ||
                searchable.contains('security') ||
                searchable.contains('threat'),
            _ => true,
          };
        }).toList();

        final count = Text(
          '${projects.length.toString().padLeft(2, '0')} PROJECTS',
          style: AppText.mono(size: 11, color: AppColors.muted),
        );
        const heading = SectionHeading(
          label: '03 / SELECTED WORK',
          title: 'Projects that bring ideas',
          accent: 'to life.',
          subtitle: 'A selection of university, personal, and learning projects.',
        );

        return SectionBlock(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (small) ...[
                heading,
                const SizedBox(height: 10),
                count,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(child: heading),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: count,
                    ),
                  ],
                ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final filter in _filters)
                    _FilterChip(
                      label: filter,
                      isSelected: _selectedFilter == filter,
                      onTap: () => setState(() => _selectedFilter = filter),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              if (projects.isEmpty)
                EmptyStateCard(
                  icon: Icons.folder_off_outlined,
                  title: _selectedFilter == 'All'
                      ? 'No projects added yet'
                      : 'No "$_selectedFilter" projects',
                  subtitle: _selectedFilter == 'All'
                      ? 'Projects added in the admin dashboard will be showcased here.'
                      : 'Try switching back to "All" to view every project.',
                  actionLabel:
                      _selectedFilter == 'All' ? null : 'Show All Projects',
                  onAction: _selectedFilter == 'All'
                      ? null
                      : () => setState(() => _selectedFilter = 'All'),
                )
              else
                ResponsiveGrid(
                  columns: R.gridColumns(context),
                  gap: 18,
                  children: [
                    for (var i = 0; i < projects.length; i++)
                      _ProjectCard(project: projects[i], index: i),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_FilterChip> createState() => _FilterChipState();
}

class _FilterChipState extends State<_FilterChip> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isHighlighted = widget.isSelected || _isHovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: ChoiceChip(
        label: Text(widget.label),
        selected: widget.isSelected,
        onSelected: (_) => widget.onTap(),
        showCheckmark: false,
        selectedColor: AppColors.cyan.o(.1),
        backgroundColor: AppColors.surface,
        side: BorderSide(
          color: isHighlighted ? AppColors.cyan : AppColors.line,
        ),
        labelStyle: AppText.body(
          size: 12,
          color: isHighlighted ? AppColors.cyan : AppColors.muted,
          weight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final Project project;
  final int index;

  const _ProjectCard({
    required this.project,
    required this.index,
  });

  IconData _iconForProject() {
    final name = project.name.toLowerCase();
    if (name.contains('car') || name.contains('makran')) {
      return Icons.directions_car_outlined;
    }
    if (name.contains('sehat') || name.contains('health')) {
      return Icons.health_and_safety_outlined;
    }
    if (name.contains('threat') || name.contains('security')) {
      return Icons.security;
    }
    if (name.contains('chat') || name.contains('ai')) {
      return Icons.auto_awesome_outlined;
    }
    if (name.contains('portfolio') || name.contains('web')) {
      return Icons.language;
    }
    return Icons.code;
  }

  @override
  Widget build(BuildContext context) {
    final hasLink = project.url.trim().isNotEmpty;
    final isGithub = project.url.toLowerCase().contains('github.com');

    return HoverCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: const BoxDecoration(
              color: AppColors.bg,
              border: Border(bottom: BorderSide(color: AppColors.line)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.cyan.o(.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cyan.o(.25)),
                  ),
                  child: Icon(_iconForProject(), size: 20, color: AppColors.cyan),
                ),
                Text(
                  'PRJ-${(index + 1).toString().padLeft(2, '0')}',
                  style: AppText.mono(size: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    style: AppText.display(size: 18, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    cleanProjectDescription(project),
                    style: AppText.body(
                      size: 13,
                      color: AppColors.muted,
                      height: 1.55,
                    ),
                  ),
                  const Spacer(),
                  if (projectTechnologyTags(project).isNotEmpty) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in projectTechnologyTags(project))
                          TagChip(tag),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  const SizedBox(height: 18),
                  if (hasLink)
                    _ActionButton(
                      label: isGithub ? 'GitHub ↗' : 'Live Demo ↗',
                      onTap: () => openUrl(project.url),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.cyan.o(.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.cyan.o(.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppText.body(
                  size: 12,
                  weight: FontWeight.w600,
                  color: AppColors.cyan,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
