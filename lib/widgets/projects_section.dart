import 'package:ikram_portpolio/widgets/add_project_dialog.dart';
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
        final projects = store.portfolioData.projects.where((p) {
          if (_selectedFilter == 'All') return true;
          return p.tags.contains(_selectedFilter);
        }).toList();
        final count = Text(
          '${projects.length.toString().padLeft(2, '0')} PROJECTS',
          style: AppText.body(size: 10, color: AppColors.muted, letterSpacing: 1.5),
        );
        const heading = SectionHeading(
          label: '03 / SELECTED WORK',
          title: 'Projects that bring ideas',
          accent: 'to life.',
          subtitle: 'A selection of university, personal and learning projects.',
        );

        final filters = ['All', 'AI & Security', 'Mobile', 'Web', 'IoT'];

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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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
                  AppButton(
                    label: 'Add Project',
                    onTap: () async {
                      if (!context.mounted) return;
                      final newProject = await showDialog<Project>(
                        context: context,
                        builder: (context) => const AddProjectDialog(),
                      );
                      if (newProject != null) {
                        if (!context.mounted) return;
                        final store = context.read<PortfolioStore>();
                        store.addProject(newProject);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 35),
              ResponsiveGrid(
                columns: R.gridColumns(context),
                gap: 18,
                children: [
                  for (var i = 0; i < projects.length; i++)
                    _ProjectCard(project: projects[i], index: i, onNav: widget.onNav),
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

  const _FilterChip({required this.label, required this.isSelected, required this.onTap});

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
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: widget.isSelected ? AppColors.cyan.withOpacity(0.1) : AppColors.surface,
            border: Border.all(
              color: isHighlighted ? AppColors.cyan : AppColors.line,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            widget.label,
            style: AppText.body(
              size: 11,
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
  final void Function(int index) onNav;

  const _ProjectCard({
    required this.project,
    required this.index,
    required this.onNav,
  });

  @override
  Widget build(BuildContext context) {
    final hasLink = project.url.isNotEmpty;
    final small = R.isSmall(context);

    // Assign a project image based on index (placeholder from unsplash)
    final imageUrl = _getProjectImageUrl(index);

    return HoverCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Project image
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Image.network(
              imageUrl,
              width: double.infinity,
              height: small ? 160 : 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: double.infinity,
                  height: small ? 160 : 200,
                  color: AppColors.surface,
                  child: const Icon(
                    Icons.code,
                    size: 48,
                    color: AppColors.muted,
                  ),
                );
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  width: double.infinity,
                  height: small ? 160 : 200,
                  color: AppColors.surface,
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.cyan),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.name,
                  style: AppText.display(size: 17, weight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 60),
                  child: Text(
                    project.description,
                    style: AppText.body(
                      size: 11.5,
                      color: AppColors.muted,
                      height: 1.5,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (hasLink)
                      _ActionButton(
                        label: 'GitHub',
                        onTap: () => openUrl(project.url),
                        primary: false,
                      ),
                    _ActionButton(
                      label: 'Live Demo',
                      onTap: () => openUrl(project.url),
                      primary: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getProjectImageUrl(int index) {
    // Use different unsplash images based on project index
    const ids = [
      '9962669381', // Makran Cars
      '8826917397', // Sehat Balochistan
      '8571779781', // ThreatLens
    ];
    final id = ids[index % ids.length];
    return 'https://images.unsplash.com/photo-$id?w=600&h=300&fit=crop';
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool primary;

  const _ActionButton({
    required this.label,
    required this.onTap,
    this.primary = true,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(0, 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: primary ? AppColors.cyan : null,
            borderRadius: BorderRadius.circular(8),
            border: primary
                ? null
                : Border.all(color: AppColors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppText.body(
                  size: 11,
                  weight: FontWeight.w700,
                  color: primary ? const Color(0xFF04111C) : AppColors.text,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.north_east,
                size: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }
}