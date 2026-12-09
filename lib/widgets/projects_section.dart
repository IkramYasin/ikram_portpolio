import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/services/portfolio_store.dart';
import 'package:ikram_portpolio/theme/app_theme.dart';
import 'package:ikram_portpolio/widgets/common.dart';

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key, required this.onNav});

  final void Function(int index) onNav;

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final small = R.isSmall(context);
    return Consumer<PortfolioStore>(
      builder: (context, store, child) {
        final allProjects = store.portfolioData.projects;

        final dynamicTags = <String>{
          'All',
          for (final p in allProjects)
            for (final tag in p.tags)
              if (tag.trim().isNotEmpty) tag.trim(),
        };
        final filters = dynamicTags.toList();
        if (!filters.contains(_selectedFilter)) {
          _selectedFilter = 'All';
        }

        final projects = allProjects.where((p) {
          if (_selectedFilter == 'All') return true;
          return p.tags.any(
            (t) => t.trim().toLowerCase() == _selectedFilter.toLowerCase(),
          );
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
                  for (final filter in filters)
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
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: widget.isSelected ? AppColors.cyan.o(.1) : AppColors.surface,
            border: Border.all(
              color: isHighlighted ? AppColors.cyan : AppColors.line,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            widget.label,
            style: AppText.body(
              size: 12,
              color: isHighlighted ? AppColors.cyan : AppColors.muted,
              weight: FontWeight.w600,
            ),
          ),
        ),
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
    final joined =
        '${project.tags.join(' ')} ${project.name}'.toLowerCase();
    if (joined.contains('security') || joined.contains('ai')) {
      return Icons.shield_outlined;
    }
    if (joined.contains('mobile') || joined.contains('flutter')) {
      return Icons.smartphone_outlined;
    }
    if (joined.contains('web')) {
      return Icons.public;
    }
    return Icons.terminal_outlined;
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
                  child: Icon(
                    _iconForProject(),
                    size: 20,
                    color: AppColors.cyan,
                  ),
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
                    project.description,
                    style: AppText.body(
                      size: 13,
                      color: AppColors.muted,
                      height: 1.55,
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (project.tags.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in project.tags) TagChip(tag),
                      ],
                    ),
                  ],
                  const Spacer(),
                  const SizedBox(height: 18),
                  if (hasLink)
                    _ActionButton(
                      label: isGithub ? 'View on GitHub' : 'Open Project',
                      onTap: () => openUrl(project.url),
                    )
                  else
                    Row(
                      children: [
                        const StatusDot(size: 6, color: AppColors.cyan),
                        const SizedBox(width: 8),
                        Text(
                          'Concept / In Development',
                          style: AppText.body(
                            size: 11.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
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
              const SizedBox(width: 6),
              const Icon(
                Icons.north_east,
                size: 13,
                color: AppColors.cyan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
